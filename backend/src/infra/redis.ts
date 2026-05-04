import Redis from 'ioredis';

export function initRedis() {
  const url = process.env.REDIS_URL || 'redis://localhost:6379';
  const redis = new Redis(url);
  redis.on('error', (err) => {
    // eslint-disable-next-line no-console
    console.error('Redis error', err);
  });
  return redis;
}

export type RedisClient = ReturnType<typeof initRedis>;
