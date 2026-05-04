/**
 * Claude LLM Adapter - Implements LLMPort using Anthropic Claude API
 * Documentation: https://docs.anthropic.com/documentation
 */

import Anthropic from '@anthropic-ai/sdk';
import {
  LLMPort,
  CommentaryGenerationParams,
  GeneratedCommentary,
} from '../../domain/ports/LLMPort';
import { CachePort } from '../../domain/ports/CachePort';

export interface ClaudeLLMConfig {
  apiKey: string;
  model?: string;
  maxTokens?: number;
}

export class ClaudeLLMAdapter implements LLMPort {
  private client: Anthropic;

  private model: string;

  private maxTokens: number;

  private tokenUsageCache = { tokensUsed: 0, approximateCost: 0 };

  constructor(
    config: ClaudeLLMConfig,
    private cache: CachePort
  ) {
    this.client = new Anthropic({ apiKey: config.apiKey });
    this.model = config.model || 'claude-3-5-sonnet-20241022';
    this.maxTokens = config.maxTokens || 1024;
  }

  async generateCommentary(params: CommentaryGenerationParams): Promise<GeneratedCommentary> {
    const cacheKey = this.buildCacheKey(params);

    // Check cache first
    const cached = await this.cache.get<GeneratedCommentary>(cacheKey);
    if (cached) return cached;

    const prompt = this.buildPrompt(params);

    try {
      const response = await (this.client as any).messages.create({
        model: this.model,
        max_tokens: this.maxTokens,
        messages: [
          {
            role: 'user',
            content: prompt,
          },
        ],
      });

      const script = response.content[0].type === 'text' ? response.content[0].text : '';
      const inputTokens = response.usage.input_tokens;
      const outputTokens = response.usage.output_tokens;
      const totalTokens = inputTokens + outputTokens;

      // Estimate duration (approximately 2.5 words per second for speech)
      const wordCount = script.split(' ').length;
      const durationMs = Math.ceil((wordCount / 2.5) * 1000);

      const result: GeneratedCommentary = {
        scriptText: script,
        durationEstimateMs: durationMs,
        tokenCount: totalTokens,
      };

      // Cache for 7 days
      await this.cache.set(cacheKey, result, 604800);

      // Track usage
      this.tokenUsageCache.tokensUsed += totalTokens;
      // Approximate cost: $3 per 1M input tokens, $15 per 1M output tokens (Claude 3.5 Sonnet)
      this.tokenUsageCache.approximateCost += (inputTokens * 3 + outputTokens * 15) / 1_000_000;

      return result;
    } catch (error) {
      console.error('Claude API error:', error);
      throw error;
    }
  }

  async generateCommentaryBatch(
    paramsList: CommentaryGenerationParams[]
  ): Promise<GeneratedCommentary[]> {
    // Check cache for all items first
    const results: GeneratedCommentary[] = [];
    const uncachedParams: CommentaryGenerationParams[] = [];
    const uncachedIndices: number[] = [];

    for (let i = 0; i < paramsList.length; i++) {
      const cacheKey = this.buildCacheKey(paramsList[i]);
      const cached = await this.cache.get<GeneratedCommentary>(cacheKey);
      if (cached) {
        results[i] = cached;
      } else {
        uncachedParams.push(paramsList[i]);
        uncachedIndices.push(i);
      }
    }

    // Generate uncached items
    if (uncachedParams.length > 0) {
      const generatedResults = await Promise.all(
        uncachedParams.map((p) => this.generateCommentary(p))
      );

      for (let i = 0; i < generatedResults.length; i++) {
        results[uncachedIndices[i]] = generatedResults[i];
      }
    }

    return results;
  }

  async estimateTokenCost(prompt: string): Promise<number> {
    // Rough estimation: 1 token ≈ 4 characters
    return Math.ceil(prompt.length / 4);
  }

  async getTokenUsageStats(): Promise<{ tokensUsed: number; approximateCost: number }> {
    return this.tokenUsageCache;
  }

  private buildCacheKey(params: CommentaryGenerationParams): string {
    const hostIds = params.hosts
      .map((h) => h.id)
      .sort()
      .join(',');
    const key = `llm:commentary:${params.fromTrack.name}:${params.toTrack.name}:${hostIds}:${params.mood || 'default'}`;
    // Create hash to avoid overly long keys
    return `llm:commentary:${Buffer.from(key).toString('base64')}`;
  }

  private buildPrompt(params: CommentaryGenerationParams): string {
    const fromTrack = `${params.fromTrack.name} by ${params.fromTrack.artists.join(', ')}`;
    const toTrack = `${params.toTrack.name} by ${params.toTrack.artists.join(', ')}`;

    let prompt = `You are a radio host commentary generator. Generate a natural, engaging transition dialogue between the following hosts:\n\n`;

    // Station identity — anchors every drop to the same voice and world.
    if (params.stationContext) {
      prompt += `**Station Premise**\n${params.stationContext.premise}\n\n`;

      if (params.stationContext.voiceWritingRules.length > 0) {
        prompt += `**TTS Voice Writing Rules (follow strictly)**\n`;
        for (const rule of params.stationContext.voiceWritingRules) {
          prompt += `- ${rule}\n`;
        }
        prompt += `\n`;
      }

      if (params.stationContext.bannedCliches.length > 0) {
        prompt += `**Never use these phrases (they are overused and must be avoided)**\n`;
        for (const phrase of params.stationContext.bannedCliches) {
          prompt += `- "${phrase}"\n`;
        }
        prompt += `\n`;
      }
    }

    // Segment type — drives structural variation.
    const segmentType = params.segmentType ?? 'transition';
    const segmentInstructions: Record<string, string> = {
      transition:
        'Write a natural track-to-track transition. Focus on the connection between the two songs.',
      'station-id':
        'Write a brief station identity drop (5–10 seconds). Reinforce the station name or premise with one sharp line.',
      bumper:
        'Write a one-liner bumper (under 10 seconds). Dry, deadpan, and specific to the listening situation.',
      observation:
        "Write an observation about the listener's situation. Wry and empathetic. The host sees them.",
      dedication:
        'Write a dedication. Name no real people. Address "everyone who..." and describe a relatable work or late-night state.',
      recurring:
        'Write a recurring segment drop. Reference something mentioned earlier in this session if callbackRefs are provided.',
    };
    prompt += `**Segment Type: ${segmentType}**\n${segmentInstructions[segmentType] ?? segmentInstructions.transition}\n\n`;

    // Anti-repetition hints — must not appear in this drop.
    if (params.antiRepetitionHints && params.antiRepetitionHints.length > 0) {
      prompt += `**Do Not Repeat (these phrases were used recently)**\n`;
      for (const phrase of params.antiRepetitionHints) {
        prompt += `- "${phrase}"\n`;
      }
      prompt += `\n`;
    }

    // Callback references — may be woven in naturally.
    if (params.callbackRefs && params.callbackRefs.length > 0) {
      prompt += `**Callback Hints (reference naturally if relevant)**\n`;
      for (const ref of params.callbackRefs) {
        prompt += `- ${ref}\n`;
      }
      prompt += `\n`;
    }

    // Host personalities.
    for (const host of params.hosts) {
      prompt += `**Host: ${host.name}**\n`;
      prompt += `- Tone: ${host.tone}\n`;
      prompt += `- Vocabulary: ${host.vocabulary.join(', ') || 'standard'}\n`;
      prompt += `- Catchphrases: ${host.catchphrases.join(', ') || 'none'}\n`;
      prompt += `- Topics: ${host.topics.join(', ') || 'general'}\n`;
      prompt += `- Style: ${host.stylePrompt}\n\n`;
    }

    prompt += `Previous song: ${fromTrack}\n`;
    prompt += `Next song: ${toTrack}\n`;

    if (params.mood) {
      prompt += `Current mood/vibe: ${params.mood}\n`;
    }

    if (params.timeOfDay) {
      prompt += `Time of day: ${params.timeOfDay}\n`;
    }

    if (params.userPreferences) {
      prompt += `User preferences:\n`;
      prompt += `- Genres: ${params.userPreferences.genres.join(', ') || 'none'}\n`;
      prompt += `- Artists: ${params.userPreferences.artists.join(', ') || 'none'}\n`;
      prompt += `- Moods: ${params.userPreferences.moods.join(', ') || 'none'}\n`;
      if (params.userPreferences.tonePreference) {
        prompt += `- Tone preference: ${params.userPreferences.tonePreference}\n`;
      }
      if (params.userPreferences.energyPreference) {
        prompt += `- Energy preference: ${params.userPreferences.energyPreference}\n`;
      }
      if (params.userPreferences.hostAffinity?.length) {
        prompt += `- Host affinity: ${params.userPreferences.hostAffinity.join(', ')}\n`;
      }
      if (params.userPreferences.exclusions) {
        prompt += `- Exclusions (artists): ${params.userPreferences.exclusions.artists.join(', ') || 'none'}\n`;
        prompt += `- Exclusions (genres): ${params.userPreferences.exclusions.genres.join(', ') || 'none'}\n`;
        prompt += `- Exclusions (topics): ${params.userPreferences.exclusions.topics.join(', ') || 'none'}\n`;
      }
    }

    if (params.topicalSummaries && params.topicalSummaries.length > 0) {
      prompt += `\nCurated topical context (safety-filtered):\n`;
      for (const topic of params.topicalSummaries) {
        prompt += `- [${topic.relevanceDomain}] ${topic.title} (${topic.source}, risk=${topic.riskCategory}, freshness=${topic.freshnessTimestamp})\n`;
        prompt += `  Summary: ${topic.summary}\n`;
        prompt += `  Tags: ${topic.topicTags.join(', ')}\n`;
      }
      prompt += `Use these topics naturally and safely only when relevant to the track transition.\n`;
    } else {
      prompt += `\nNo safe topical context is available. Generate a non-topical music transition commentary only.\n`;
    }

    prompt += `\nGenerate a 20-30 second natural dialogue (300-400 characters) where the hosts talk to each other about the transition between these songs. The dialogue should feel natural, incorporate their personalities, and be engaging for the listener.\n\n`;
    prompt += `Format: <Host>: dialogue\n<Other Host>: response\n\nGenerate only the dialogue, no other text.`;

    return prompt;
  }
}
