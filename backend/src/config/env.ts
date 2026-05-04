import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: path.resolve(process.cwd(), '.env') });

export interface Config {
  // Server
  nodeEnv: string;
  port: number;
  logLevel: string;

  // Database
  databaseUrl: string;
  timescaleEnabled: boolean;

  // Redis
  redisUrl: string;
  bullRedisUrl: string;
  bullQueuePrefix: string;

  // Spotify
  spotifyClientId: string;
  spotifyClientSecret: string;
  spotifyRedirectUri: string;

  // Claude API
  claudeApiKey: string;
  claudeModel: string;
  claudeMaxTokens: number;

  // ElevenLabs
  elevenLabsApiKey: string;
  elevenLabsVoiceId: string;

  // AWS / LocalStack
  s3Endpoint: string;
  s3Bucket: string;
  awsRegion: string;
  awsAccessKeyId: string;
  awsSecretAccessKey: string;

  // JWT
  jwtSecret: string;
  jwtExpiry: string;

  // CloudFront
  cloudfrontDomain: string;

  // Rate Limiting
  rateLimitWindowMs: number;
  rateLimitMaxRequests: number;
  rateLimitLlmRequestsPerHour: number;

  // Cache TTL (in seconds)
  cachePreferencesTtl: number;
  cachePlaylistTtl: number;
  cacheCommentaryTtl: number;
  cacheSessionTtl: number;

  // Monitoring
  sentryDsn?: string;
  datadogApiKey?: string;

  // Monetization foundation
  monetizationPolicyEnabled: boolean;
  adsRuntimeEnabled: boolean;
  defaultUserTier: 'FREE' | 'PAID';
  freeTierMaxAdsPerHour: number;
  adPolicyVersion: string;
  adPolicyEffectiveFrom: string;

  // Feature flags
  enableCollaborativeFiltering: boolean;
}

export function loadConfig(): Config {
  return {
    nodeEnv: process.env.NODE_ENV || 'development',
    port: Number(process.env.PORT || 3000),
    logLevel: process.env.LOG_LEVEL || 'debug',

    databaseUrl: process.env.DATABASE_URL || '',
    timescaleEnabled: process.env.TIMESCALE_ENABLED === 'true',

    redisUrl: process.env.REDIS_URL || 'redis://localhost:6379',
    bullRedisUrl: process.env.BULL_REDIS_URL || 'redis://localhost:6379',
    bullQueuePrefix: process.env.BULL_QUEUE_PREFIX || 'wannabeats:queues:',

    spotifyClientId: process.env.SPOTIFY_CLIENT_ID || '',
    spotifyClientSecret: process.env.SPOTIFY_CLIENT_SECRET || '',
    spotifyRedirectUri:
      process.env.SPOTIFY_REDIRECT_URI || 'http://localhost:3000/api/v1/auth/callback',

    claudeApiKey: process.env.CLAUDE_API_KEY || '',
    claudeModel: process.env.CLAUDE_MODEL || 'claude-3-5-sonnet-20241022',
    claudeMaxTokens: Number(process.env.CLAUDE_MAX_TOKENS || 1024),

    elevenLabsApiKey: process.env.ELEVENLABS_API_KEY || '',
    elevenLabsVoiceId: process.env.ELEVENLABS_VOICE_ID || '',

    s3Endpoint: process.env.S3_ENDPOINT || 'http://localhost:4566',
    s3Bucket: process.env.S3_BUCKET || 'wannabeats-voices',
    awsRegion: process.env.AWS_REGION || 'us-east-1',
    awsAccessKeyId: process.env.AWS_ACCESS_KEY_ID || 'test',
    awsSecretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || 'test',

    jwtSecret: process.env.JWT_SECRET || 'dev-secret-key-change-in-production',
    jwtExpiry: process.env.JWT_EXPIRY || '90d',

    cloudfrontDomain: process.env.CLOUDFRONT_DOMAIN || '',

    rateLimitWindowMs: Number(process.env.RATE_LIMIT_WINDOW_MS || 900000),
    rateLimitMaxRequests: Number(process.env.RATE_LIMIT_MAX_REQUESTS || 100),
    rateLimitLlmRequestsPerHour: Number(process.env.RATE_LIMIT_LLM_REQUESTS_PER_HOUR || 500),

    cachePreferencesTtl: Number(process.env.CACHE_PREFERENCES_TTL || 86400),
    cachePlaylistTtl: Number(process.env.CACHE_PLAYLIST_TTL || 3600),
    cacheCommentaryTtl: Number(process.env.CACHE_COMMENTARY_TTL || 604800),
    cacheSessionTtl: Number(process.env.CACHE_SESSION_TTL || 3600),

    sentryDsn: process.env.SENTRY_DSN,
    datadogApiKey: process.env.DATADOG_API_KEY,

    monetizationPolicyEnabled: process.env.MONETIZATION_POLICY_ENABLED === 'true',
    adsRuntimeEnabled: process.env.ADS_RUNTIME_ENABLED === 'true',
    defaultUserTier: process.env.DEFAULT_USER_TIER === 'PAID' ? 'PAID' : 'FREE',
    freeTierMaxAdsPerHour: Number(process.env.FREE_TIER_MAX_ADS_PER_HOUR || 0),
    adPolicyVersion: process.env.AD_POLICY_VERSION || 'mvp-hidden-v1',
    adPolicyEffectiveFrom: process.env.AD_POLICY_EFFECTIVE_FROM || new Date(0).toISOString(),

    enableCollaborativeFiltering: process.env.ENABLE_COLLABORATIVE_FILTERING !== 'false',
  };
}
