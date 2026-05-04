import type { Config } from '../config/env';

export type UserTier = 'FREE' | 'PAID';

export interface AdPolicy {
  adsEnabled: boolean;
  maxAdsPerHour: number;
  policyVersion: string;
  effectiveFrom: string;
}

export interface MonetizationContext {
  tier: UserTier;
  adPolicy: AdPolicy;
}

/**
 * MVP baseline: all users are free-tier and ad-free.
 * Server-side flags allow progressive activation later without API contract changes.
 */
export function resolveMonetizationContext(config: Config, tier?: UserTier): MonetizationContext {
  const resolvedTier = tier ?? config.defaultUserTier;
  const adsEnabled =
    config.monetizationPolicyEnabled && config.adsRuntimeEnabled && resolvedTier === 'FREE';

  return {
    tier: resolvedTier,
    adPolicy: {
      adsEnabled,
      maxAdsPerHour: adsEnabled ? config.freeTierMaxAdsPerHour : 0,
      policyVersion: config.adPolicyVersion,
      effectiveFrom: config.adPolicyEffectiveFrom,
    },
  };
}
