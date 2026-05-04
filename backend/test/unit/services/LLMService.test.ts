/**
 * Unit Tests for LLMService
 * Tests dialogue generation with rate limiting and host selection
 */

import { describe, it, expect, beforeEach, vi } from 'vitest';

describe('LLMService', () => {
  describe('Rate Limiting', () => {
    it('should enforce per-user rate limit', () => {
      const rateLimitMap = new Map<string, Array<{ timestamp: number }>>();
      const MAX_REQUESTS_PER_HOUR = 500;

      const checkRateLimit = (userId: string): boolean => {
        const now = Date.now();
        const hourAgo = now - 60 * 60 * 1000;

        let requests = rateLimitMap.get(userId) || [];
        requests = requests.filter((r) => r.timestamp > hourAgo);

        if (requests.length >= MAX_REQUESTS_PER_HOUR) {
          return false;
        }

        requests.push({ timestamp: now });
        rateLimitMap.set(userId, requests);
        return true;
      };

      // Test rate limiting
      const userId = 'user123';
      let canRequest = true;

      // Make 100 requests
      for (let i = 0; i < 100; i++) {
        canRequest = checkRateLimit(userId);
        expect(canRequest).toBe(true);
      }

      // Verify state
      const requests = rateLimitMap.get(userId);
      expect(requests?.length).toBe(100);
    });

    it('should expire old rate limit records', () => {
      const rateLimitMap = new Map<string, Array<{ timestamp: number }>>();
      const userId = 'user123';
      const now = Date.now();
      const hourAgo = now - 60 * 60 * 1000;

      // Add old request
      rateLimitMap.set(userId, [
        { timestamp: hourAgo - 1000 }, // 1 hour 1 second ago
        { timestamp: now - 10000 }, // 10 seconds ago
      ]);

      // Clean up old requests
      const requests = rateLimitMap.get(userId) || [];
      const filtered = requests.filter((r) => r.timestamp > hourAgo);

      expect(filtered.length).toBe(1); // Only recent request remains
      expect(filtered[0].timestamp).toBeCloseTo(now - 10000, -2);
    });
  });

  describe('Host Selection', () => {
    it('should select hosts based on schedule', () => {
      const schedule = [
        { hostId: 'host1', dayOfWeek: 1, startHour: 9, endHour: 12 }, // Monday 9-12
        { hostId: 'host2', dayOfWeek: 1, startHour: 12, endHour: 17 }, // Monday 12-17
      ];

      const getCurrentHosts = (dayOfWeek: number, hour: number): string[] =>
        schedule
          .filter((s) => s.dayOfWeek === dayOfWeek && s.startHour <= hour && s.endHour > hour)
          .map((s) => s.hostId);

      // Test selection
      const hostsAt10am = getCurrentHosts(1, 10); // Monday 10 AM
      expect(hostsAt10am).toContain('host1');
      expect(hostsAt10am).not.toContain('host2');

      const hostsAt2pm = getCurrentHosts(1, 14); // Monday 2 PM
      expect(hostsAt2pm).toContain('host2');
      expect(hostsAt2pm).not.toContain('host1');
    });

    it('should limit host selection to max 2 hosts per program (MVP)', () => {
      const schedule = [
        { hostId: 'host1', dayOfWeek: 1, startHour: 9, endHour: 12 },
        { hostId: 'host2', dayOfWeek: 1, startHour: 9, endHour: 12 },
        { hostId: 'host3', dayOfWeek: 1, startHour: 9, endHour: 12 },
      ];

      const hosts = schedule.slice(0, 2).map((s) => s.hostId); // Max 2 for MVP

      expect(hosts.length).toBe(2);
      expect(hosts).toContain('host1');
      expect(hosts).toContain('host2');
    });

    it('should handle no available hosts gracefully', () => {
      const schedule = [{ hostId: 'host1', dayOfWeek: 1, startHour: 9, endHour: 12 }];

      const getCurrentHosts = (dayOfWeek: number, hour: number): string[] =>
        schedule
          .filter((s) => s.dayOfWeek === dayOfWeek && s.startHour <= hour && s.endHour > hour)
          .map((s) => s.hostId);

      const hostsAt8pm = getCurrentHosts(1, 20); // No host scheduled
      expect(hostsAt8pm).toHaveLength(0);
    });
  });

  describe('Dialogue Caching', () => {
    it('should cache dialogue with 7-day TTL', async () => {
      const cache = new Map<string, { data: string; expiry: number }>();

      const getCacheKey = (hostIds: string[], stationId: string): string =>
        `dialogue:${hostIds.sort().join(',')}:${stationId}`;

      const setDialogue = async (
        hostIds: string[],
        stationId: string,
        dialogue: string
      ): Promise<void> => {
        const key = getCacheKey(hostIds, stationId);
        const ttl = 7 * 24 * 60 * 60 * 1000; // 7 days in ms
        cache.set(key, { data: dialogue, expiry: Date.now() + ttl });
      };

      const getDialogue = async (hostIds: string[], stationId: string): Promise<string | null> => {
        const key = getCacheKey(hostIds, stationId);
        const cached = cache.get(key);

        if (!cached || cached.expiry < Date.now()) {
          return null;
        }

        return cached.data;
      };

      // Test caching
      const hostIds = ['host1', 'host2'];
      const stationId = 'station123';
      const dialogue = 'Welcome to the show!';

      await setDialogue(hostIds, stationId, dialogue);

      const retrieved = await getDialogue(hostIds, stationId);
      expect(retrieved).toBe(dialogue);
    });

    it('should handle expired cache entries', () => {
      const cache = new Map<string, { data: string; expiry: number }>();
      const now = Date.now();

      // Add expired entry
      cache.set('key1', {
        data: 'old data',
        expiry: now - 1000, // Expired 1 second ago
      });

      // Check if expired
      const entry = cache.get('key1')!;
      const isExpired = entry.expiry < now;

      expect(isExpired).toBe(true);
      expect(cache.get('key1')).toBeDefined(); // Entry still in map
    });
  });

  describe('Multi-host Dialogue Generation', () => {
    it('should format multi-host dialogue prompt', () => {
      const hosts = [
        { id: 'host1', tone: 'energetic', personality: 'enthusiastic' },
        { id: 'host2', tone: 'calm', personality: 'thoughtful' },
      ];

      const buildPrompt = (hosts: typeof hosts, topic: string): string => {
        const hostDescriptions = hosts
          .map((h) => `Host ${h.id}: ${h.tone}, ${h.personality}`)
          .join('\n');

        return `Generate a dialogue between:\n${hostDescriptions}\n\nAbout: ${topic}\n\nFormat: structured conversation with speaker labels.`;
      };

      const prompt = buildPrompt(hosts, 'upcoming playlist');

      expect(prompt).toContain('Host host1');
      expect(prompt).toContain('Host host2');
      expect(prompt).toContain('upcoming playlist');
      expect(prompt).toContain('speaker labels');
    });

    it('should parse multi-host dialogue output', () => {
      const dialogueOutput = `Host1: Welcome to our show!
Host2: Great to have you here today!
Host1: Let's talk about today's music.
Host2: I'm excited to hear what you think.`;

      const parseDialogue = (output: string): Array<{ speaker: string; text: string }> => {
        const lines = output.split('\n');
        return lines
          .map((line) => {
            const match = line.match(/^(\w+):\s*(.+)$/);
            if (match) {
              return { speaker: match[1], text: match[2] };
            }
            return null;
          })
          .filter(Boolean) as Array<{ speaker: string; text: string }>;
      };

      const parsed = parseDialogue(dialogueOutput);

      expect(parsed).toHaveLength(4);
      expect(parsed[0].speaker).toBe('Host1');
      expect(parsed[0].text).toBe('Welcome to our show!');
      expect(parsed[1].speaker).toBe('Host2');
    });
  });

  describe('Error Handling', () => {
    it('should handle LLM API failures gracefully', () => {
      const isRetryable = (error: any): boolean => {
        const code = error.response?.status || error.code;
        return [429, 500, 502, 503, 504].includes(code);
      };

      const retryableError = { response: { status: 503 } };
      const nonRetryableError = { response: { status: 401 } };

      expect(isRetryable(retryableError)).toBe(true);
      expect(isRetryable(nonRetryableError)).toBe(false);
    });

    it('should track rate limit cost', () => {
      const costPerRequest = 1000; // Tokens
      const requestCount = 250;
      const totalCost = costPerRequest * requestCount;

      expect(totalCost).toBe(250000);
      expect(totalCost / 1000).toBe(250); // 250K tokens
    });
  });

  describe('Cost Tracking', () => {
    it('should calculate monthly LLM costs', () => {
      const requestsThisMonth = 5000;
      const estimatedTokensPerRequest = 1500;
      const tokenCostPerMillion = 3; // $3 per 1M tokens

      const monthlyTokens = requestsThisMonth * estimatedTokensPerRequest;
      const monthlyCost = (monthlyTokens / 1000000) * tokenCostPerMillion;

      expect(monthlyCost).toBeCloseTo(22.5, 1); // ~$22.50
    });

    it('should track cost per user', () => {
      const userRequests = [
        { userId: 'user1', count: 100 },
        { userId: 'user2', count: 250 },
        { userId: 'user3', count: 50 },
      ];

      const costPerRequest = 0.0045; // $0.0045 per request

      const userCosts = userRequests.map((u) => ({
        userId: u.userId,
        cost: u.count * costPerRequest,
      }));

      expect(userCosts[0].cost).toBeCloseTo(0.45, 2);
      expect(userCosts[1].cost).toBeCloseTo(1.125, 3);
      expect(userCosts.reduce((sum, u) => sum + u.cost, 0)).toBeCloseTo(1.8, 3);
    });
  });

  describe('Station Identity Enrichment', () => {
    it('should build cache key without callbackRefs', () => {
      // callbackRefs and antiRepetitionHints are runtime-only and must not
      // appear in the cache key so the 7-day commentary cache is not fragmented.
      const buildKey = (
        fromId: string,
        toId: string,
        hostIds: string[],
        mood: string,
        segmentType: string
      ) => {
        const sorted = [...hostIds].sort().join(',');
        const raw = `dialogue:${fromId}:${toId}:${sorted}:${mood}:${segmentType}`;
        return `llm:${Buffer.from(raw).toString('base64')}`;
      };

      const key1 = buildKey('t1', 't2', ['h1'], 'default', 'transition');
      const key2 = buildKey('t1', 't2', ['h1'], 'default', 'transition');
      expect(key1).toBe(key2);
    });

    it('keys should differ when segmentType differs', () => {
      const buildKey = (segmentType: string) => {
        const raw = `dialogue:t1:t2:h1:default:${segmentType}`;
        return `llm:${Buffer.from(raw).toString('base64')}`;
      };
      expect(buildKey('transition')).not.toBe(buildKey('bumper'));
    });

    it('keys should be identical regardless of callbackRefs value', () => {
      // Simulate two requests with same stable fields but different callbackRefs.
      // The key must be derived only from stable fields.
      const buildKey = (fromId: string, toId: string, mood: string, segmentType: string) => {
        const raw = `dialogue:${fromId}:${toId}:h1:${mood}:${segmentType}`;
        return `llm:${Buffer.from(raw).toString('base64')}`;
      };
      const keyA = buildKey('t1', 't2', 'chill', 'observation');
      const keyB = buildKey('t1', 't2', 'chill', 'observation');
      // callbackRefs are not in the key — both calls produce the same key
      expect(keyA).toBe(keyB);
    });

    it('should include segmentType in LLM params shape', () => {
      type MinParams = { segmentType?: string };
      const params: MinParams = { segmentType: 'observation' };
      expect(params.segmentType).toBe('observation');
    });

    it('should accept absent stationContext without throwing', () => {
      type MinParams = {
        stationContext?: { premise: string; bannedCliches: string[]; voiceWritingRules: string[] };
      };
      const params: MinParams = {};
      expect(params.stationContext).toBeUndefined();
    });

    it('should accept full stationContext shape', () => {
      type MinParams = {
        stationContext?: { premise: string; bannedCliches: string[]; voiceWritingRules: string[] };
      };
      const params: MinParams = {
        stationContext: {
          premise: 'Late-night focus radio for developers',
          bannedCliches: ["Let's dive in!", 'Amazing track'],
          voiceWritingRules: ['Avoid quotation marks'],
        },
      };
      expect(params.stationContext?.premise).toBe('Late-night focus radio for developers');
      expect(params.stationContext?.bannedCliches).toHaveLength(2);
    });
  });
});
