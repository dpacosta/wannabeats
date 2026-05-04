/**
 * Voice Service Port - Outgoing port for ElevenLabs TTS integration
 * Based on: https://docs.elevenlabs.io/api-reference
 */

export interface VoiceProfile {
  voiceId: string;
  name: string;
  stability: number; // 0.0-1.0, recommended 0.75
  similarityBoost: number; // 0.0-1.0, recommended 0.85
}

export interface TextToSpeechParams {
  text: string;
  voiceProfile: VoiceProfile;
  modelId?: string; // e.g., "eleven_monolog_100k_v1"
  languageCode?: string; // ISO 639-1 code
}

export interface AudioFileMetadata {
  url: string; // S3 or CloudFront URL
  durationMs: number;
  sizeBytes: number;
  formatMimeType: string; // e.g., "audio/mpeg"
}

export interface VoicePort {
  /**
   * Synthesize text to speech using specified voice profile
   * Returns S3/CloudFront URL
   * Based on: https://docs.elevenlabs.io/api-reference/text-to-speech
   */
  synthesizeText(params: TextToSpeechParams): Promise<AudioFileMetadata>;

  /**
   * Batch synthesize multiple texts for cost optimization
   * Usually called during off-peak hours
   */
  synthesizeTextBatch(paramsList: TextToSpeechParams[]): Promise<AudioFileMetadata[]>;

  /**
   * Get available voices
   * Based on: https://docs.elevenlabs.io/api-reference/get-voices
   */
  getAvailableVoices(): Promise<Array<{ voice_id: string; name: string; accent: string }>>;

  /**
   * Get details of a specific voice
   */
  getVoiceDetails(voiceId: string): Promise<{
    voice_id: string;
    name: string;
    samples: Array<{ sample_id: string; file_name: string }>;
  }>;

  /**
   * Get current character usage
   * For cost tracking and budget monitoring
   */
  getCharacterUsage(): Promise<{ characterCount: number; characterLimit: number }>;
}
