/**
 * Cache Port - Outgoing port for Redis caching
 * Used for: user preferences, playlists, commentaries, session state, rate limiting
 */

export interface CachePort {
  /**
   * Get a value from cache
   */
  get<T = any>(key: string): Promise<T | null>;

  /**
   * Set a value in cache with optional TTL
   */
  set<T = any>(key: string, value: T, ttlSeconds?: number): Promise<void>;

  /**
   * Get and set atomically (SET with NX option)
   */
  getSet<T = any>(key: string, value: T, ttlSeconds?: number): Promise<T | null>;

  /**
   * Delete a key
   */
  delete(key: string): Promise<void>;

  /**
   * Delete multiple keys by pattern
   */
  deletePattern(pattern: string): Promise<number>;

  /**
   * Check if key exists
   */
  exists(key: string): Promise<boolean>;

  /**
   * Get all keys matching pattern
   */
  keys(pattern: string): Promise<string[]>;

  /**
   * Increment numeric value
   */
  increment(key: string, amount?: number): Promise<number>;

  /**
   * Decrement numeric value
   */
  decrement(key: string, amount?: number): Promise<number>;

  /**
   * Add item to set
   */
  addToSet(key: string, values: string[]): Promise<void>;

  /**
   * Get all items from set
   */
  getSetMembers(key: string): Promise<string[]>;

  /**
   * Remove item from set
   */
  removeFromSet(key: string, values: string[]): Promise<void>;

  /**
   * Check if value is in set
   */
  isMemberOfSet(key: string, value: string): Promise<boolean>;

  /**
   * Get cache statistics
   */
  getStats(): Promise<{ memoryUsage: number; keyCount: number; evictionRate: number }>;

  /**
   * Flush all cache (be careful!)
   */
  flush(): Promise<void>;
}
