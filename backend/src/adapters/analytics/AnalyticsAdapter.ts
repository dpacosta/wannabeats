/**
 * Analytics Adapter - Implements AnalyticsPort for tracking events and metrics
 */

import {
  AnalyticsPort,
  AnalyticsEvent,
  CostMetric,
  PerformanceMetric,
} from '../../domain/ports/AnalyticsPort';

export interface AnalyticsStoreConfig {
  enabled: boolean;
  sentryDsn?: string;
  datadogApiKey?: string;
}

export class AnalyticsAdapter implements AnalyticsPort {
  private events: AnalyticsEvent[] = [];

  private costs: CostMetric[] = [];

  private performanceMetrics: PerformanceMetric[] = [];

  private flushInterval: NodeJS.Timeout | null = null;

  constructor(private config: AnalyticsStoreConfig) {
    if (config.enabled && process.env.NODE_ENV === 'production') {
      // Initialize error tracking (Sentry)
      if (config.sentryDsn) {
        // Would initialize Sentry here
      }

      // Initialize APM (Datadog)
      if (config.datadogApiKey) {
        // Would initialize Datadog here
      }

      // Auto-flush every 30 seconds in production
      this.flushInterval = setInterval(() => this.flush(), 30000);
    }
  }

  async trackEvent(event: AnalyticsEvent): Promise<void> {
    if (!this.config.enabled) return;

    this.events.push(event);
    console.debug(`[Analytics] Event: ${event.name}`, event);
  }

  async trackCost(metric: CostMetric): Promise<void> {
    if (!this.config.enabled) return;

    this.costs.push(metric);
    console.debug(`[Analytics] Cost: ${metric.service} - $${metric.amount}`, metric);
  }

  async trackPerformanceMetric(metric: PerformanceMetric): Promise<void> {
    if (!this.config.enabled) return;

    this.performanceMetrics.push(metric);
    console.debug(`[Analytics] Perf: ${metric.name} - ${metric.value}ms`, metric);
  }

  async trackException(error: Error, context?: Record<string, any>): Promise<void> {
    if (!this.config.enabled) return;

    console.error('[Analytics] Exception:', error, context);

    // In production, send to Sentry
    if (this.config.sentryDsn) {
      // Would send to Sentry here
    }
  }

  async getCostSummary(startDate: Date, endDate: Date): Promise<Record<string, number>> {
    const summary: Record<string, number> = {
      spotify: 0,
      claude: 0,
      elevenlabs: 0,
      storage: 0,
    };

    for (const cost of this.costs) {
      if (cost.timestamp >= startDate && cost.timestamp <= endDate) {
        summary[cost.service] = (summary[cost.service] || 0) + cost.amount;
      }
    }

    return summary;
  }

  async getPerformanceSummary(metricName: string): Promise<{
    count: number;
    avgValue: number;
    maxValue: number;
    minValue: number;
  }> {
    const filtered = this.performanceMetrics.filter((m) => m.name === metricName);

    if (filtered.length === 0) {
      return { count: 0, avgValue: 0, maxValue: 0, minValue: 0 };
    }

    const values = filtered.map((m) => m.value);
    const sum = values.reduce((a, b) => a + b, 0);

    return {
      count: filtered.length,
      avgValue: sum / filtered.length,
      maxValue: Math.max(...values),
      minValue: Math.min(...values),
    };
  }

  async getActiveUserCount(): Promise<number> {
    const uniqueUserIds = new Set<string>();
    const fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000);

    for (const event of this.events) {
      if (event.userId && event.timestamp >= fiveMinutesAgo) {
        uniqueUserIds.add(event.userId);
      }
    }

    return uniqueUserIds.size;
  }

  async flush(): Promise<void> {
    if (
      this.events.length === 0 &&
      this.costs.length === 0 &&
      this.performanceMetrics.length === 0
    ) {
      return;
    }

    console.info(
      `[Analytics] Flushing: ${this.events.length} events, ${this.costs.length} costs, ${this.performanceMetrics.length} metrics`
    );

    // In production, would send to analytics backend
    if (process.env.NODE_ENV === 'production') {
      // TODO: Send to analytics backend (Posthog, Amplitude, etc.)
    }

    this.events = [];
    this.costs = [];
    this.performanceMetrics = [];
  }

  destroy(): void {
    if (this.flushInterval) {
      clearInterval(this.flushInterval);
    }
  }
}
