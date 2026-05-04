/**
 * Analytics Port - Outgoing port for tracking metrics and events
 * Used for: cost tracking, user behavior, performance monitoring
 */

export interface AnalyticsEvent {
  name: string;
  timestamp: Date;
  userId?: string;
  stationId?: string;
  properties?: Record<string, any>;
  tags?: Record<string, string>;
}

export interface CostMetric {
  service: 'spotify' | 'claude' | 'elevenlabs' | 'storage';
  amount: number; // USD or token count
  timestamp: Date;
  metadata?: Record<string, any>;
}

export interface PerformanceMetric {
  name: string; // e.g., "recommendation_engine.execution_time"
  value: number; // milliseconds or other unit
  timestamp: Date;
  tags?: Record<string, string>;
}

export interface AnalyticsPort {
  /**
   * Track a user/system event
   */
  trackEvent(event: AnalyticsEvent): Promise<void>;

  /**
   * Track cost incurred (for budget monitoring)
   */
  trackCost(metric: CostMetric): Promise<void>;

  /**
   * Track performance metric
   */
  trackPerformanceMetric(metric: PerformanceMetric): Promise<void>;

  /**
   * Track exception/error
   */
  trackException(error: Error, context?: Record<string, any>): Promise<void>;

  /**
   * Get cost summary for a date range
   */
  getCostSummary(startDate: Date, endDate: Date): Promise<Record<string, number>>;

  /**
   * Get performance metrics summary
   */
  getPerformanceSummary(metricName: string): Promise<{
    count: number;
    avgValue: number;
    maxValue: number;
    minValue: number;
  }>;

  /**
   * Get user session count
   */
  getActiveUserCount(): Promise<number>;

  /**
   * Flush/flush analytics (usually batched, but can force)
   */
  flush(): Promise<void>;
}
