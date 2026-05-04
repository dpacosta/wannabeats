import { Service } from 'typedi';
import type { TopicalSummary } from '../domain/models/TopicalSummary';

interface CuratedTopicSeed {
  source: string;
  title: string;
  summary: string;
  topicTags: string[];
  relevanceDomain: TopicalSummary['relevanceDomain'];
  riskCategory: TopicalSummary['riskCategory'];
}

@Service()
export class TopicalContextService {
  // Curated, pre-vetted seed summaries for MVP fallback until external ingestion is integrated.
  private readonly curatedSeeds: CuratedTopicSeed[] = [
    {
      source: 'music-weekly-editorial',
      title: 'Indie and alt-pop collaborations are trending this week',
      summary:
        'Editors report rising listener engagement around indie and alt-pop crossover releases and remixes.',
      topicTags: ['indie', 'alt-pop', 'new-releases'],
      relevanceDomain: 'music',
      riskCategory: 'low',
    },
    {
      source: 'chart-monitor',
      title: 'Upbeat late-night tracks gain momentum in weekend playlists',
      summary:
        'Recent chart movement shows higher save rates for upbeat tracks in late-evening listening sessions.',
      topicTags: ['charts', 'weekend', 'energy'],
      relevanceDomain: 'music',
      riskCategory: 'low',
    },
    {
      source: 'culture-digest',
      title: 'Short-form creator playlists continue influencing discovery',
      summary:
        'Playlist snippets from creator communities are increasingly shaping what audiences queue next.',
      topicTags: ['discovery', 'creators', 'playlist-culture'],
      relevanceDomain: 'culture',
      riskCategory: 'low',
    },
    {
      source: 'social-trend-brief',
      title: 'Mood-based listening challenges are spreading across social platforms',
      summary:
        'Communities are sharing themed listening challenges focused on mood, focus, and nostalgia.',
      topicTags: ['social', 'mood', 'community'],
      relevanceDomain: 'social-trends',
      riskCategory: 'low',
    },
    {
      source: 'general-news-curated',
      title: 'Festival lineups highlight genre blending and emerging artists',
      summary:
        'Curated entertainment coverage points to more cross-genre programming and discovery slots.',
      topicTags: ['festivals', 'genre-blending', 'emerging-artists'],
      relevanceDomain: 'general-news',
      riskCategory: 'medium',
    },
  ];

  private readonly blockedTags = new Set(['politics', 'war', 'elections', 'hard-news']);

  getCuratedTopicalSummaries(options: {
    stationTheme?: string;
    hostTopics?: string[];
    limit?: number;
  }): TopicalSummary[] {
    const limit = options.limit || 3;
    const hostTopics = (options.hostTopics || []).map((t) => t.toLowerCase());
    const stationTheme = options.stationTheme?.toLowerCase();

    const safe = this.curatedSeeds.filter((seed) => this.isSafe(seed));

    const scored = safe
      .map((seed) => {
        const tags = seed.topicTags.map((t) => t.toLowerCase());
        let score = 0;

        if (
          stationTheme &&
          tags.some((tag) => tag.includes(stationTheme) || stationTheme.includes(tag))
        ) {
          score += 2;
        }

        if (
          hostTopics.length > 0 &&
          tags.some((tag) => hostTopics.some((ht) => tag.includes(ht) || ht.includes(tag)))
        ) {
          score += 2;
        }

        if (seed.relevanceDomain === 'music') {
          score += 1;
        }

        return { seed, score };
      })
      .sort((a, b) => b.score - a.score)
      .slice(0, limit)
      .map(({ seed }) => ({
        source: seed.source,
        title: seed.title,
        summary: seed.summary,
        topicTags: seed.topicTags,
        freshnessTimestamp: new Date().toISOString(),
        riskCategory: seed.riskCategory,
        relevanceDomain: seed.relevanceDomain,
      }));

    return scored;
  }

  private isSafe(seed: CuratedTopicSeed): boolean {
    if (seed.riskCategory === 'high') {
      return false;
    }

    for (const tag of seed.topicTags) {
      if (this.blockedTags.has(tag.toLowerCase())) {
        return false;
      }
    }

    return true;
  }
}
