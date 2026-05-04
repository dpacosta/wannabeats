/**
 * Redis Cache Adapter - Implements CachePort using Redis
 */

import Redis from 'ioredis';
import { CachePort } from '../../domain/ports/CachePort';

export class RedisCacheAdapter implements CachePort {
  constructor(private redis: Redis) {}

  async get<T = any>(key: string): Promise<T | null> {
    const value = await this.redis.get(key);
    if (!value) return null;
    try {
      return JSON.parse(value) as T;
    } catch {
      return value as T;
    }
  }

  async set<T = any>(key: string, value: T, ttlSeconds?: number): Promise<void> {
    const serialized = typeof value === 'string' ? value : JSON.stringify(value);
    if (ttlSeconds) {
      await this.redis.setex(key, ttlSeconds, serialized);
    } else {
      await this.redis.set(key, serialized);
    }
  }

  async getSet<T = any>(key: string, value: T, ttlSeconds?: number): Promise<T | null> {
    const serialized = typeof value === 'string' ? value : JSON.stringify(value);
    const previous = await this.redis.getset(key, serialized);
    if (ttlSeconds) {
      await this.redis.expire(key, ttlSeconds);
    }
    if (!previous) return null;
    try {
      return JSON.parse(previous) as T;
    } catch {
      return previous as T;
    }
  }

  async delete(key: string): Promise<void> {
    await this.redis.del(key);
  }

  async deletePattern(pattern: string): Promise<number> {
    const keys = await this.redis.keys(pattern);
    if (keys.length === 0) return 0;
    await this.redis.del(...keys);
    return keys.length;
  }

  async exists(key: string): Promise<boolean> {
    const result = await this.redis.exists(key);
    return result === 1;
  }

  async keys(pattern: string): Promise<string[]> {
    return await this.redis.keys(pattern);
  }

  async increment(key: string, amount = 1): Promise<number> {
    return await this.redis.incrby(key, amount);
  }

  async decrement(key: string, amount = 1): Promise<number> {
    return await this.redis.decrby(key, amount);
  }

  async addToSet(key: string, values: string[]): Promise<void> {
    await this.redis.sadd(key, ...values);
  }

  async getSetMembers(key: string): Promise<string[]> {
    return await this.redis.smembers(key);
  }

  async removeFromSet(key: string, values: string[]): Promise<void> {
    await this.redis.srem(key, ...values);
  }

  async isMemberOfSet(key: string, value: string): Promise<boolean> {
    const result = await this.redis.sismember(key, value);
    return result === 1;
  }

  async getStats(): Promise<{ memoryUsage: number; keyCount: number; evictionRate: number }> {
    const info = await this.redis.info('memory');
    const dbSize = await this.redis.dbsize();

    // Parse memory info
    const lines = info.split('\r\n');
    let memoryUsage = 0;
    for (const line of lines) {
      if (line.startsWith('used_memory:')) {
        memoryUsage = parseInt(line.split(':')[1]);
        break;
      }
    }

    return {
      memoryUsage,
      keyCount: dbSize,
      evictionRate: 0, // Would need to track over time
    };
  }

  async flush(): Promise<void> {
    await this.redis.flushdb();
  }
}
