import 'reflect-metadata';
import express from 'express';
import 'express-async-errors';
import http from 'http';
import { Server as SocketIOServer } from 'socket.io';
import Redis from 'ioredis';
import swaggerUi from 'swagger-ui-express';
import helmet from 'helmet';
import cors from 'cors';
import { loadConfig } from './config/env';
import { loadSecretsFromAWS } from './config/secrets';
import { setupContainer, Container } from './bootstrap/container';
import { SocketManager } from './websocket/SocketManager';
import { swaggerSpec } from './swagger/config';
import { createAuthRouter } from './api/routes/auth';
import { createStationsRouter } from './api/routes/stations';
import { createHostsRouter } from './api/routes/hosts';
import { createUserRouter } from './api/routes/user';
import { rateLimitMiddleware } from './api/middleware/rateLimit';
import { JobQueueManager } from './jobs/JobQueueManager';
import { playlistGenerationJobProcessor } from './jobs/PlaylistGenerationJob';
import { commentaryPregenerationJobProcessor } from './jobs/CommentaryPregenerationJob';
import { cacheWarmupJobProcessor } from './jobs/CacheWarmupJob';

async function start(): Promise<void> {
  // Load secrets from AWS Secrets Manager (if configured) before config parsing
  await loadSecretsFromAWS();
  const config = loadConfig();

  // Initialize DI container
  await setupContainer();

  const app = express();
  const server = http.createServer(app);

  // Socket.io setup
  const io = new SocketIOServer(server, {
    cors: {
      origin: '*', // tightened below for express routes
      credentials: true,
    },
  });

  // Middleware
  app.use(helmet());
  // Limit JSON payload size
  app.use(express.json({ limit: '100kb' }));

  // CORS: allow only known origins in production
  const allowedOrigins: string[] = [];
  if (config.nodeEnv === 'development') {
    allowedOrigins.push('http://localhost:3000');
    allowedOrigins.push('http://localhost:8080');
    allowedOrigins.push('http://localhost:5000');
    allowedOrigins.push('http://localhost:18080');
    allowedOrigins.push('http://localhost:8081');
  }
  if (config.cloudfrontDomain) {
    allowedOrigins.push(`https://${config.cloudfrontDomain}`);
  }
  app.use(cors({ origin: allowedOrigins.length ? allowedOrigins : '*', credentials: true }));

  // Global rate limiter
  app.use(rateLimitMiddleware);

  // Health check route
  app.get('/api/v1/health', (_req, res) => res.json({ status: 'ok', timestamp: new Date() }));

  // Swagger UI Documentation
  app.use(
    '/api-docs',
    swaggerUi.serve,
    swaggerUi.setup(swaggerSpec, {
      swaggerOptions: {
        persistAuthorization: true,
      },
    })
  );

  // Initialize WebSocket manager
  const socketManager = Container.get(SocketManager);
  socketManager.initialize(io);

  // Initialize Job Queue Manager
  const redis = Container.get('Redis');
  const jobQueueManager = new JobQueueManager(redis, config);
  await jobQueueManager.initialize();

  // Register job processors
  jobQueueManager.registerWorker('playlist-generation', playlistGenerationJobProcessor, 1);
  jobQueueManager.registerWorker('commentary-pregen', commentaryPregenerationJobProcessor, 2);
  jobQueueManager.registerWorker('cache-warmup', cacheWarmupJobProcessor, 1);

  // Schedule recurring jobs
  try {
    // Playlist generation: Every day at 3:00 AM UTC
    await jobQueueManager.scheduleJob(
      'playlist-generation',
      'generate-popular-playlists',
      { timestamp: new Date() },
      '0 3 * * *' // 3 AM UTC daily
    );

    // Commentary pre-generation: Every 6 hours
    await jobQueueManager.scheduleJob(
      'commentary-pregen',
      'pregen-commentaries',
      { timestamp: new Date() },
      '0 */6 * * *' // Every 6 hours
    );

    // Cache warmup: Every 12 hours
    await jobQueueManager.scheduleJob(
      'cache-warmup',
      'warmup-cache',
      { timestamp: new Date() },
      '0 */12 * * *' // Every 12 hours
    );

    console.warn('✅ Job schedules registered');
  } catch (error) {
    console.error('Failed to schedule jobs:', error);
  }

  // Register API routes
  app.use('/api/v1/auth', createAuthRouter());
  app.use('/api/v1/stations', createStationsRouter());
  app.use('/api/v1/hosts', createHostsRouter());
  app.use('/api/v1/user', createUserRouter());

  // Error handling middleware
  app.use((err: any, req: express.Request, res: express.Response, next: express.NextFunction) => {
    console.error('Unhandled error:', err);
    res.status(500).json({
      error: 'Internal server error',
      message: config.nodeEnv === 'development' ? err.message : undefined,
    });
  });

  const port = config.port || 3000;
  const serverInstance = server.listen(port, () => {
    console.warn(`✅ Server listening on http://localhost:${port}`);
    console.warn(`🔌 WebSocket ready on ws://localhost:${port}`);
  });

  // Graceful shutdown
  process.on('SIGTERM', async () => {
    console.warn('🛑 SIGTERM received, shutting down gracefully...');
    serverInstance.close(() => {
      console.warn('✅ Server closed');
    });
    await jobQueueManager.close();
    process.exit(0);
  });

  process.on('SIGINT', async () => {
    console.warn('🛑 SIGINT received, shutting down gracefully...');
    serverInstance.close(() => {
      console.warn('✅ Server closed');
    });
    await jobQueueManager.close();
    process.exit(0);
  });
}

start().catch((err) => {
  console.error('❌ Failed to start server:', err);
  process.exit(1);
});
