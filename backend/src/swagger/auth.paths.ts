/**
 * @swagger
 * /api/v1/auth/login:
 *   get:
 *     summary: Initiate Spotify OAuth flow
 *     tags:
 *       - Authentication
 *     responses:
 *       200:
 *         description: OAuth authorization URL
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 authUrl:
 *                   type: string
 *
 * /api/v1/auth/callback:
 *   post:
 *     summary: OAuth callback handler (Spotify currently)
 *     tags:
 *       - Authentication
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               code:
 *                 type: string
 *               state:
 *                 type: string
 *     responses:
 *       200:
 *         description: Authentication successful
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 accessToken:
 *                   type: string
 *                 expiresIn:
 *                   type: integer
 *                 userId:
 *                   type: string
 *                 provider:
 *                   type: string
 *                   example: spotify
 *                 externalProfile:
 *                   type: object
 *                   description: Provider-neutral profile payload for future multi-provider support.
 *                 spotifyProfile:
 *                   type: object
 *                   description: Legacy Spotify-specific profile payload (kept for backward compatibility).
 *       401:
 *         description: Authentication failed
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 * /api/v1/auth/refresh:
 *   post:
 *     summary: Refresh JWT access token
 *     tags:
 *       - Authentication
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               refreshToken:
 *                 type: string
 *     responses:
 *       200:
 *         description: Token refreshed successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 accessToken:
 *                   type: string
 *                 expiresIn:
 *                   type: integer
 *
 * /api/v1/auth/me:
 *   get:
 *     summary: Get current user info
 *     tags:
 *       - Authentication
 *     security:
 *       - BearerAuth: []
 *     responses:
 *       200:
 *         description: Current user information
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 userId:
 *                   type: string
 *       401:
 *         description: Unauthorized
 *
 * /api/v1/auth/logout:
 *   post:
 *     summary: Logout and invalidate JWT token
 *     tags:
 *       - Authentication
 *     security:
 *       - BearerAuth: []
 *     responses:
 *       200:
 *         description: Logout successful
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 */
export const authPaths = {};
