/**
 * Auth Routes - Spotify OAuth and JWT token management
 */

import express from 'express';
import jwt from 'jsonwebtoken';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import { z } from 'zod';
import type { Config } from '../../config/env';
import type { CachePort } from '../../domain/ports/CachePort';
import { authMiddleware, type AuthenticatedRequest } from '../middleware/auth';
import { validateBody } from '../middleware/validation';
import { encrypt as symEncrypt, decrypt as symDecrypt } from '../../utils/crypto';
import { encryptWithKms, decryptWithKms, looksLikeKmsPayload } from '../../utils/kmsCrypto';
import { resolveMonetizationContext } from '../../domain/monetization';

const PRIMARY_MUSIC_PROVIDER = 'spotify';

interface SpotifyTokenResponse {
  access_token: string;
  refresh_token: string;
  expires_in: number;
  token_type: string;
}

interface SpotifyUserResponse {
  id: string;
  display_name?: string;
  email?: string;
  images?: { url: string }[];
  country?: string;
  external_urls?: Record<string, string>;
}

const refreshTokenCacheKey = (provider: string, userId: string): string =>
  `music:${provider}:refresh:${userId}`;

const legacySpotifyRefreshTokenCacheKey = (userId: string): string => `spotify:refresh:${userId}`;

export const createAuthRouter = () => {
  const router = express.Router();
  const config = Container.get('Config');
  const cache = Container.get('CachePort');

  const getStoredRefreshToken = async (userId: string): Promise<string | null> => {
    const scoped = await cache.get<string>(refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, userId));
    if (scoped) return scoped;

    const legacy = await cache.get<string>(legacySpotifyRefreshTokenCacheKey(userId));
    return legacy || null;
  };

  /**
   * GET /api/v1/auth/login
   * Initiate Spotify OAuth flow
   * Returns: { authUrl }
   */
  router.get('/login', async (req: express.Request, res: express.Response): Promise<void> => {
    try {
      const state = Math.random().toString(36).substring(7);

      // Store state token with 10 minute expiry for CSRF protection
      await cache.set(`oauth:state:${state}`, 'pending', 10 * 60);

      // If client provided a PKCE code_challenge, persist it tied to state
      const codeChallenge = String(req.query.code_challenge || '');
      if (codeChallenge) {
        await cache.set(`oauth:pkce:${state}`, codeChallenge, 10 * 60);
      }

      const authUrl = new URL('https://accounts.spotify.com/authorize');
      authUrl.searchParams.append('client_id', config.spotifyClientId);
      authUrl.searchParams.append('response_type', 'code');
      authUrl.searchParams.append('redirect_uri', config.spotifyRedirectUri);
      authUrl.searchParams.append('state', state);
      authUrl.searchParams.append('scope', 'user-read-private user-read-email user-library-read');

      res.json({ authUrl: authUrl.toString() });
    } catch (error) {
      console.error('Login route error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  /**
   * POST /api/v1/auth/callback
   * Spotify OAuth callback handler
   * Body: { code, state }
   * Returns: { accessToken, expiresIn, userId, spotifyProfile }
   */
  const callbackSchema = z.object({
    code: z.string(),
    state: z.string(),
    code_verifier: z.string().optional(),
  });

  router.post(
    '/callback',
    validateBody(callbackSchema),
    async (req: express.Request, res: express.Response): Promise<void> => {
      try {
        const { code, state, code_verifier } = req.body as {
          code: string;
          state: string;
          code_verifier?: string;
        };

        if (!code) {
          return void res.status(400).json({ error: 'Missing authorization code' });
        }

        if (!state) {
          return void res.status(400).json({ error: 'Missing state parameter' });
        }

        // Verify CSRF state token
        const cachedState = await cache.get(`oauth:state:${state}`);
        if (!cachedState) {
          return void res.status(403).json({ error: 'Invalid or expired state token' });
        }

        // If PKCE was used when initiating login, require code_verifier and include it in token exchange
        const pkceChallenge = await cache.get(`oauth:pkce:${state}`);
        const tokenBody: Record<string, string> = {
          grant_type: 'authorization_code',
          code,
          redirect_uri: config.spotifyRedirectUri,
        };
        if (pkceChallenge) {
          if (!code_verifier)
            return void res.status(400).json({ error: 'Missing code_verifier for PKCE' });
          tokenBody.code_verifier = code_verifier;
        }

        // Exchange code for access token from Spotify
        const tokenResponse = await fetch('https://accounts.spotify.com/api/token', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            Authorization: `Basic ${Buffer.from(`${config.spotifyClientId}:${config.spotifyClientSecret}`).toString('base64')}`,
          },
          body: new URLSearchParams(tokenBody).toString(),
        });

        if (!tokenResponse.ok) {
          console.error('Spotify token exchange failed:', await tokenResponse.text());
          return void res.status(401).json({ error: 'Failed to exchange authorization code' });
        }

        const spotifyTokens = (await tokenResponse.json()) as SpotifyTokenResponse;

        // Get user profile from Spotify
        const userResponse = await fetch('https://api.spotify.com/v1/me', {
          headers: {
            Authorization: `Bearer ${spotifyTokens.access_token}`,
          },
        });

        if (!userResponse.ok) {
          console.error('Spotify user profile failed:', await userResponse.text());
          return void res.status(401).json({ error: 'Failed to fetch user profile' });
        }

        const spotifyUser = (await userResponse.json()) as SpotifyUserResponse;
        const prisma = Container.get('PrismaClient');

        // Upsert app-level user record and default new users to FREE tier via schema default.
        const appUser = await prisma.user.upsert({
          where: { spotifyId: spotifyUser.id },
          update: {
            displayName: spotifyUser.display_name || null,
            email: spotifyUser.email || null,
            profileImage: spotifyUser.images?.[0]?.url || null,
            accessToken: spotifyTokens.access_token || null,
            tokenExpiry: spotifyTokens.expires_in
              ? new Date(Date.now() + Number(spotifyTokens.expires_in) * 1000)
              : null,
            updatedAt: new Date(),
          },
          create: {
            spotifyId: spotifyUser.id,
            displayName: spotifyUser.display_name || null,
            email: spotifyUser.email || null,
            profileImage: spotifyUser.images?.[0]?.url || null,
            accessToken: spotifyTokens.access_token || null,
            tokenExpiry: spotifyTokens.expires_in
              ? new Date(Date.now() + Number(spotifyTokens.expires_in) * 1000)
              : null,
          },
        });

        // Generate JWT access token (short-lived)
        const jwtToken = jwt.sign({ userId: appUser.id }, config.jwtSecret, {
          expiresIn: '24h',
        });

        const monetization = resolveMonetizationContext(config, appUser.tier);

        // Store Spotify refresh token encrypted in cache for later token refresh
        try {
          const kmsKeyId = process.env.REFRESH_TOKEN_KMS_KEY_ID || '';
          const encKey = process.env.REFRESH_TOKEN_ENCRYPTION_KEY || '';
          if (!kmsKeyId && !encKey)
            console.warn(
              'No refresh token encryption configured; refresh tokens will be stored in plaintext'
            );
          let toStore: string;
          if (kmsKeyId) {
            toStore = await encryptWithKms(spotifyTokens.refresh_token, kmsKeyId);
          } else {
            toStore = encKey
              ? symEncrypt(spotifyTokens.refresh_token, encKey)
              : spotifyTokens.refresh_token;
          }
          await cache.set(
            refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, appUser.id),
            toStore,
            30 * 24 * 60 * 60
          );
        } catch (err) {
          console.error('Failed to store encrypted refresh token:', err);
          // fallback to plain set
          await cache.set(
            refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, appUser.id),
            spotifyTokens.refresh_token,
            30 * 24 * 60 * 60
          );
        }

        // Clean up state token
        await cache.delete(`oauth:state:${state}`);

        res.json({
          accessToken: jwtToken,
          expiresIn: 24 * 60 * 60, // 24 hours in seconds
          userId: appUser.id,
          provider: PRIMARY_MUSIC_PROVIDER,
          externalProfile: {
            id: spotifyUser.id,
            displayName: spotifyUser.display_name,
            email: spotifyUser.email,
            country: spotifyUser.country,
            externalUrls: spotifyUser.external_urls,
          },
          spotifyProfile: {
            id: spotifyUser.id,
            displayName: spotifyUser.display_name,
            email: spotifyUser.email,
            country: spotifyUser.country,
            externalUrls: spotifyUser.external_urls,
          },
          monetization,
        });
      } catch (error) {
        console.error('Auth callback error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * POST /api/v1/auth/refresh
   * Refresh JWT access token using Spotify refresh token
   * Body: { refreshToken }
   * Returns: { accessToken, expiresIn }
   */
  const refreshSchema = z.object({ refreshToken: z.string().optional() });

  router.post(
    '/refresh',
    validateBody(refreshSchema),
    async (req: express.Request, res: express.Response): Promise<void> => {
      try {
        const { refreshToken } = req.body as { refreshToken?: string };

        // Prefer server-side stored refresh token tied to authenticated user
        let tokenToUse = refreshToken;
        let authHeader = req.headers.authorization;
        if (authHeader?.startsWith('Bearer ')) {
          try {
            const decoded = jwt.verify(authHeader.substring(7), config.jwtSecret) as {
              userId: string;
            };
            const stored = await getStoredRefreshToken(decoded.userId);
            if (stored) {
              const kmsKeyId = process.env.REFRESH_TOKEN_KMS_KEY_ID || '';
              const encKey = process.env.REFRESH_TOKEN_ENCRYPTION_KEY || '';
              if (kmsKeyId && looksLikeKmsPayload(String(stored))) {
                tokenToUse = await decryptWithKms(String(stored));
              } else if (encKey) {
                tokenToUse = symDecrypt(String(stored), encKey);
              } else {
                tokenToUse = String(stored);
              }
            }
          } catch (_tokenDecryptError) {
            // If token retrieval or decryption fails, fall back to provided refresh token
            console.warn('Failed to retrieve server-side refresh token, using provided token');
            tokenToUse = refreshToken;
          }
        }

        if (!tokenToUse) {
          return void res.status(400).json({ error: 'Missing refresh token' });
        }

        // Exchange Spotify refresh token for new access token
        const tokenResponse = await fetch('https://accounts.spotify.com/api/token', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            Authorization: `Basic ${Buffer.from(`${config.spotifyClientId}:${config.spotifyClientSecret}`).toString('base64')}`,
          },
          body: new URLSearchParams({
            grant_type: 'refresh_token',
            refresh_token: tokenToUse,
          }).toString(),
        });

        if (!tokenResponse.ok) {
          console.error('Spotify token refresh failed:', await tokenResponse.text());
          return void res.status(401).json({ error: 'Failed to refresh token' });
        }

        const spotifyTokens = (await tokenResponse.json()) as SpotifyTokenResponse;

        // Get user ID from JWT if available, else from Spotify
        let userId: string | undefined;
        authHeader = req.headers.authorization;
        if (authHeader?.startsWith('Bearer ')) {
          try {
            const decoded = jwt.verify(authHeader.substring(7), config.jwtSecret) as {
              userId: string;
            };
            userId = decoded.userId;
          } catch (error) {
            // Invalid JWT, will need to use Spotify user endpoint
          }
        }

        if (!userId) {
          const userResponse = await fetch('https://api.spotify.com/v1/me', {
            headers: {
              Authorization: `Bearer ${spotifyTokens.access_token}`,
            },
          });

          if (userResponse.ok) {
            const spotifyUser = (await userResponse.json()) as SpotifyUserResponse;
            const prisma = Container.get('PrismaClient');

            const appUser = await prisma.user.upsert({
              where: { spotifyId: spotifyUser.id },
              update: {
                displayName: spotifyUser.display_name || null,
                email: spotifyUser.email || null,
                profileImage: spotifyUser.images?.[0]?.url || null,
                updatedAt: new Date(),
              },
              create: {
                spotifyId: spotifyUser.id,
                displayName: spotifyUser.display_name || null,
                email: spotifyUser.email || null,
                profileImage: spotifyUser.images?.[0]?.url || null,
              },
            });
            userId = appUser.id;
          }
        }

        // Generate new JWT token
        const jwtToken = jwt.sign({ userId }, config.jwtSecret, {
          expiresIn: '24h',
        });

        // Update cached refresh token if spotify returned a refreshed one
        if (userId && spotifyTokens.refresh_token) {
          try {
            const kmsKeyId = process.env.REFRESH_TOKEN_KMS_KEY_ID || '';
            const encKey = process.env.REFRESH_TOKEN_ENCRYPTION_KEY || '';
            let toStore: string;
            if (kmsKeyId) {
              toStore = await encryptWithKms(spotifyTokens.refresh_token, kmsKeyId);
            } else {
              toStore = encKey
                ? symEncrypt(spotifyTokens.refresh_token, encKey)
                : spotifyTokens.refresh_token;
            }
            await cache.set(
              refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, userId),
              toStore,
              30 * 24 * 60 * 60
            );
          } catch (err) {
            console.error('Failed to store encrypted refresh token on refresh response:', err);
            await cache.set(
              refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, userId),
              spotifyTokens.refresh_token,
              30 * 24 * 60 * 60
            );
          }
        }

        res.json({
          accessToken: jwtToken,
          expiresIn: 24 * 60 * 60,
        });
      } catch (error) {
        console.error('Token refresh error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * GET /api/v1/auth/me
   * Get current user info (requires auth)
   */
  router.get(
    '/me',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response): Promise<void> => {
      try {
        if (!req.userId) {
          return void res.status(401).json({ error: 'Unauthorized' });
        }

        const prisma = Container.get('PrismaClient');
        const user = await prisma.user.findUnique({
          where: { id: req.userId },
          select: { tier: true },
        });

        res.json({
          userId: req.userId,
          monetization: resolveMonetizationContext(config, user?.tier),
        });
      } catch (error) {
        console.error('Get current user error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  /**
   * POST /api/v1/auth/logout
   * Logout and invalidate JWT token
   */
  router.post(
    '/logout',
    authMiddleware,
    async (req: AuthenticatedRequest, res: express.Response): Promise<void> => {
      try {
        if (req.userId && req.token) {
          // Store token in blacklist
          await cache.set(`token:blacklist:${req.token}`, 'true', 24 * 60 * 60);
        }

        // Also remove stored refresh token for this user
        if (req.userId) {
          await cache.delete(refreshTokenCacheKey(PRIMARY_MUSIC_PROVIDER, req.userId));
          await cache.delete(legacySpotifyRefreshTokenCacheKey(req.userId));
        }

        res.json({ success: true });
      } catch (error) {
        console.error('Logout error:', error);
        res.status(500).json({ error: 'Internal server error' });
      }
    }
  );

  return router;
};

export default createAuthRouter;
