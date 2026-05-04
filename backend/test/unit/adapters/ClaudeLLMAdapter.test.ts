import { describe, it, expect, vi, beforeEach } from 'vitest';
import { ClaudeLLMAdapter } from '../../../src/adapters/llm/ClaudeLLMAdapter';
import type { CachePort } from '../../../src/domain/ports/CachePort';

// Access the private buildPrompt method via type cast for white-box testing.
type AdapterWithBuildPrompt = ClaudeLLMAdapter & { buildPrompt: (p: any) => string };

const BASE_PARAMS = {
  fromTrack: { name: 'Song A', artists: ['Artist A'] },
  toTrack: { name: 'Song B', artists: ['Artist B'] },
  hosts: [
    {
      id: 'h1',
      name: 'Sonny',
      tone: 'dry',
      vocabulary: [],
      catchphrases: [],
      topics: [],
      stylePrompt: 'Deadpan late-night host',
    },
  ],
};

describe('Claude LLM Adapter', () => {
  let claudeAdapter: AdapterWithBuildPrompt;
  let mockCache: Partial<CachePort>;

  beforeEach(() => {
    mockCache = {
      get: vi.fn().mockResolvedValue(null),
      set: vi.fn().mockResolvedValue(undefined),
      delete: vi.fn().mockResolvedValue(undefined),
    };

    claudeAdapter = new ClaudeLLMAdapter(
      { apiKey: 'test-key' },
      mockCache as any
    ) as AdapterWithBuildPrompt;
  });

  describe('buildPrompt — base behaviour', () => {
    it('should include track names in prompt', () => {
      const prompt = claudeAdapter.buildPrompt(BASE_PARAMS);
      expect(prompt).toContain('Song A');
      expect(prompt).toContain('Song B');
    });

    it('should include host name and tone', () => {
      const prompt = claudeAdapter.buildPrompt(BASE_PARAMS);
      expect(prompt).toContain('Sonny');
      expect(prompt).toContain('dry');
    });

    it('should include fallback segment type instruction when none provided', () => {
      const prompt = claudeAdapter.buildPrompt(BASE_PARAMS);
      expect(prompt).toContain('transition');
    });
  });

  describe('buildPrompt — station identity enrichment', () => {
    it('should include station premise when stationContext is present', () => {
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        stationContext: {
          premise: 'Late-night focus radio for developers',
          bannedCliches: [],
          voiceWritingRules: [],
        },
      });
      expect(prompt).toContain('Late-night focus radio for developers');
      expect(prompt).toContain('Station Premise');
    });

    it('should include banned clichés as explicit avoidance instruction', () => {
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        stationContext: {
          premise: 'Focus station',
          bannedCliches: ["Let's dive in!", 'Amazing track'],
          voiceWritingRules: [],
        },
      });
      expect(prompt).toContain("Let's dive in!");
      expect(prompt).toContain('Amazing track');
      expect(prompt).toContain('Never use');
    });

    it('should include TTS voice writing rules', () => {
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        stationContext: {
          premise: 'Focus station',
          bannedCliches: [],
          voiceWritingRules: ['Avoid quotation marks', 'Encode emotion in word choice'],
        },
      });
      expect(prompt).toContain('Avoid quotation marks');
      expect(prompt).toContain('Encode emotion in word choice');
      expect(prompt).toContain('TTS Voice Writing Rules');
    });

    it('should include segment type instruction', () => {
      const prompt = claudeAdapter.buildPrompt({ ...BASE_PARAMS, segmentType: 'observation' });
      expect(prompt).toContain('observation');
      expect(prompt.toLowerCase()).toMatch(/segment type/);
    });

    it('should include anti-repetition hints as do-not-repeat instruction', () => {
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        antiRepetitionHints: ['still here', 'slow night'],
      });
      expect(prompt).toContain('still here');
      expect(prompt).toContain('slow night');
      expect(prompt).toContain('Do Not Repeat');
    });

    it('should include callback references', () => {
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        callbackRefs: ['mentioned the inbox earlier'],
      });
      expect(prompt).toContain('mentioned the inbox earlier');
      expect(prompt).toContain('Callback Hints');
    });

    it('should omit identity sections when stationContext is undefined', () => {
      const prompt = claudeAdapter.buildPrompt(BASE_PARAMS);
      expect(prompt).not.toContain('Station Premise');
      expect(prompt).not.toContain('TTS Voice Writing Rules');
      expect(prompt).not.toContain('Never use');
    });

    it('should omit anti-repetition section when antiRepetitionHints is empty', () => {
      const prompt = claudeAdapter.buildPrompt({ ...BASE_PARAMS, antiRepetitionHints: [] });
      expect(prompt).not.toContain('Do Not Repeat');
    });

    it('should omit callbacks section when callbackRefs is empty', () => {
      const prompt = claudeAdapter.buildPrompt({ ...BASE_PARAMS, callbackRefs: [] });
      expect(prompt).not.toContain('Callback Hints');
    });

    it('should produce a prompt within a reasonable token budget for identity-enriched transitions', () => {
      // ~4 chars per token; 1200 token target = 4800 chars
      const prompt = claudeAdapter.buildPrompt({
        ...BASE_PARAMS,
        stationContext: {
          premise: 'Late-night focus radio for developers who work past midnight.',
          bannedCliches: ["Let's dive in!", 'Amazing track', "You're going to love this"],
          voiceWritingRules: [
            'Avoid quotation marks',
            'Encode emotion in word choice',
            'Write short declarative sentences',
          ],
        },
        segmentType: 'observation',
        callbackRefs: ['mentioned the inbox earlier'],
        antiRepetitionHints: ['still here', 'slow night'],
      });
      expect(prompt.length).toBeLessThan(4800);
    });
  });
});
