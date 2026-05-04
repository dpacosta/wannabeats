export type TopicRiskCategory = 'low' | 'medium' | 'high';

export type TopicRelevanceDomain = 'music' | 'culture' | 'social-trends' | 'general-news';

export interface TopicalSummary {
  source: string;
  title: string;
  summary: string;
  topicTags: string[];
  freshnessTimestamp: string;
  riskCategory: TopicRiskCategory;
  relevanceDomain: TopicRelevanceDomain;
}
