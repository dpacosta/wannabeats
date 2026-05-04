/**
 * Storage Port - Outgoing port for S3 / LocalStack object storage
 * Based on: AWS S3 API, LocalStack S3 emulation
 */

export interface StorageObjectMetadata {
  key: string;
  contentType: string;
  contentLength: number;
  lastModified: Date;
  etag: string;
}

export interface StoragePutParams {
  key: string; // S3 object key
  body: Buffer | string;
  contentType: string;
  metadata?: Record<string, string>;
  expirationDays?: number; // For lifecycle policy
  tagging?: Record<string, string>;
}

export interface StoragePort {
  /**
   * Get signed presigned URL for reading an object (public access, time-limited)
   * Based on: AWS S3 Presigned URLs
   */
  getPresignedUrl(key: string, expirationSeconds?: number): Promise<string>;

  /**
   * Upload object to storage
   * Based on: AWS S3 PutObject
   */
  putObject(params: StoragePutParams): Promise<{ key: string; etag: string }>;

  /**
   * Get object metadata
   */
  getObjectMetadata(key: string): Promise<StorageObjectMetadata>;

  /**
   * Delete object
   * Based on: AWS S3 DeleteObject
   */
  deleteObject(key: string): Promise<void>;

  /**
   * Delete multiple objects (batch)
   */
  deleteObjects(keys: string[]): Promise<void>;

  /**
   * List objects with prefix
   * Based on: AWS S3 ListObjectsV2
   */
  listObjects(prefix: string, maxKeys?: number): Promise<StorageObjectMetadata[]>;

  /**
   * Check if object exists
   */
  objectExists(key: string): Promise<boolean>;
}
