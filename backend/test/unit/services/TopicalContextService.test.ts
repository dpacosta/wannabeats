import { describe, it, expect } from 'vitest';
import { TopicalContextService } from '../../../src/services/TopicalContextService';

describe('TopicalContextService', () => {
  const service = new TopicalContextService();

  it('returns only safe curated summaries with freshness metadata', () => {
    const summaries = service.getCuratedTopicalSummaries({
      stationTheme: 'indie',
      hostTopics: ['playlist', 'discovery'],
      limit: 3,
    });

    expect(summaries.length).toBeGreaterThan(0);
    expect(summaries.length).toBeLessThanOrEqual(3);

    for (const summary of summaries) {
      expect(summary.riskCategory).not.toBe('high');
      expect(summary.freshnessTimestamp).toBeDefined();
      expect(summary.topicTags.length).toBeGreaterThan(0);
    }
  });

  it('respects the provided limit', () => {
    const summaries = service.getCuratedTopicalSummaries({
      limit: 2,
    });

    expect(summaries).toHaveLength(2);
  });
});
