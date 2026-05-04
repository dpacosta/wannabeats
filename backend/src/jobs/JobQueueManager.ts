/**
 * Job Queue Manager - Setup and configuration for Bull queue
 */

import { Queue, Worker } from 'bullmq';
import Redis from 'ioredis';
import type { Config } from '../config/env';

export class JobQueueManager {
  private redis: Redis;

  private config: Config;

  private queues: Map<string, Queue> = new Map();

  private workers: Map<string, Worker> = new Map();

  constructor(redis: Redis, config: Config) {
    this.redis = redis;
    this.config = config;
  }

  /**
   * Initialize all job queues
   */
  async initialize(): Promise<void> {
    // Create queues
    this.createQueue('playlist-generation');
    this.createQueue('commentary-pregen');
    this.createQueue('cache-warmup');

    console.warn('✅ Job queues initialized');
  }

  /**
   * Create a named queue with scheduler
   */
  private createQueue(name: string): Queue {
    const queue = new Queue(name, {
      connection: this.redis,
      defaultJobOptions: {
        attempts: 3,
        backoff: {
          type: 'exponential',
          delay: 2000, // 2 seconds initial delay
        },
        removeOnComplete: {
          age: 3600, // Keep completed jobs for 1 hour
        },
      },
    });

    this.queues.set(name, queue);

    return queue;
  }

  /**
   * Get queue by name
   */
  getQueue(name: string): Queue | undefined {
    return this.queues.get(name);
  }

  /**
   * Register a job processor
   */
  registerWorker(
    queueName: string,
    processor: (job: any) => Promise<any>,
    concurrency: number = 1
  ): Worker {
    const worker = new Worker(queueName, processor, {
      connection: this.redis,
      concurrency,
    });

    worker.on('completed', (job) => {
      console.warn(`✅ Job ${job.id} completed: ${job.name}`);
    });

    worker.on('failed', (job, err) => {
      console.error(`❌ Job ${job?.id} failed: ${job?.name}`, err);
    });

    worker.on('error', (error) => {
      console.error('Worker error:', error);
    });

    this.workers.set(`${queueName}-${this.workers.size}`, worker);

    return worker;
  }

  /**
   * Schedule a recurring job
   */
  async scheduleJob(
    queueName: string,
    jobName: string,
    data: any,
    cronExpression: string
  ): Promise<void> {
    const queue = this.getQueue(queueName);
    if (!queue) {
      throw new Error(`Queue ${queueName} not found`);
    }

    // Add a repeating job with cron schedule
    await queue.add(jobName, data, {
      repeat: {
        pattern: cronExpression,
      },
    });

    console.warn(`⏰ Scheduled recurring job: ${jobName} with pattern ${cronExpression}`);
  }

  /**
   * Enqueue a job immediately
   */
  async enqueueJob(
    queueName: string,
    jobName: string,
    data: any,
    priority?: number
  ): Promise<string> {
    const queue = this.getQueue(queueName);
    if (!queue) {
      throw new Error(`Queue ${queueName} not found`);
    }

    const job = await queue.add(jobName, data, {
      ...(priority && { priority }),
    });

    console.warn(`📋 Enqueued job: ${jobName} (ID: ${job.id})`);
    return job.id?.toString() || '';
  }

  /**
   * Clean up resources
   */
  async close(): Promise<void> {
    // Close all workers
    for (const worker of this.workers.values()) {
      await worker.close();
    }

    // No explicit QueueScheduler instances to close for this BullMQ build

    // Close all queues
    for (const queue of this.queues.values()) {
      await queue.close();
    }

    console.warn('✅ Job queue manager closed');
  }
}
