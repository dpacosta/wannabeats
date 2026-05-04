/**
 * LLM Port - Outgoing port for Claude API interactions (multi-host dialogue generation)
 * Based on: https://docs.anthropic.com/documentation
 */

export interface HostPersonality {
  id: string;
  name: string;
  tone: string; // e.g., "professional", "casual", "energetic"
  vocabulary: string[];
  catchphrases: string[];
  topics: string[]; // Knowledge domains
  stylePrompt: string; // Full system prompt
}

export interface LlmUserPreferences {
  genres: string[];
  artists: string[];
  moods: string[];
  tonePreference?: string;
  energyPreference?: string;
  hostAffinity?: string[];
  exclusions?: {
    artists: string[];
    genres: string[];
    topics: string[];
  };
}

export interface LlmTopicalSummary {
  source: string;
  title: string;
  summary: string;
  topicTags: string[];
  freshnessTimestamp: string;
  riskCategory: 'low' | 'medium' | 'high';
  relevanceDomain: 'music' | 'culture' | 'social-trends' | 'general-news';
}

export type SegmentType =
  | 'transition'
  | 'station-id'
  | 'bumper'
  | 'observation'
  | 'dedication'
  | 'recurring';

export interface LlmStationContext {
  /** One-sentence station concept used to ground every drop in the same voice/world. */
  premise: string;
  /** Exact phrases the LLM must never output (prevents audible repetition). */
  bannedCliches: string[];
  /**
   * TTS-aware prose rules passed verbatim into the prompt.
   * E.g. "Avoid quotation marks — ElevenLabs reads them as character voices."
   */
  voiceWritingRules: string[];
}

export interface CommentaryGenerationParams {
  fromTrack: { name: string; artists: string[] };
  toTrack: { name: string; artists: string[] };
  hosts: HostPersonality[]; // Multiple hosts for dialogue
  mood?: string; // "chill", "energetic", etc.
  timeOfDay?: string; // "morning", "afternoon", "evening", "night"
  userPreferences?: LlmUserPreferences;
  topicalSummaries?: LlmTopicalSummary[];
  /** Station narrative context. When present, commentary is anchored to the station's identity. */
  stationContext?: LlmStationContext;
  /** Structural type of this drop. Drives tone and length variation between consecutive drops. */
  segmentType?: SegmentType;
  /**
   * Short-lived session callbacks the LLM may reference naturally.
   * Excluded from the commentary cache key — safe to vary per session.
   */
  callbackRefs?: string[];
  /**
   * Phrases generated in recent drops that must not be repeated.
   * Excluded from the commentary cache key — safe to vary per session.
   */
  antiRepetitionHints?: string[];
}

export interface GeneratedCommentary {
  scriptText: string; // Multi-host dialogue script
  durationEstimateMs: number;
  tokenCount: number; // For cost tracking
}

export interface LLMPort {
  /**
   * Generate multi-host commentary (dialogue) between hosts for track transition
   * Returns a dialogue script where hosts can interact with each other
   */
  generateCommentary(params: CommentaryGenerationParams): Promise<GeneratedCommentary>;

  /**
   * Generate a batch of commentaries for cost optimization
   * Usually called during off-peak hours
   */
  generateCommentaryBatch(paramsList: CommentaryGenerationParams[]): Promise<GeneratedCommentary[]>;

  /**
   * Get estimated token cost for a prompt
   * Used for budget monitoring and decision-making
   */
  estimateTokenCost(prompt: string): Promise<number>;

  /**
   * Check current token usage and cost
   * Should be cached/updated periodically
   */
  getTokenUsageStats(): Promise<{ tokensUsed: number; approximateCost: number }>;
}
