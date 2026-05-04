/**
 * LocalStack Storage Adapter - Implements StoragePort using AWS S3 (via LocalStack)
 */

import {
  S3Client,
  PutObjectCommand,
  GetObjectCommand,
  DeleteObjectCommand,
  DeleteObjectsCommand,
  ListObjectsV2Command,
  HeadObjectCommand,
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import {
  StoragePort,
  StoragePutParams,
  StorageObjectMetadata,
} from '../../domain/ports/StoragePort';

export interface LocalStackStorageConfig {
  endpoint: string; // e.g., "http://localhost:4566"
  bucket: string;
  region: string;
  credentials: {
    accessKeyId: string;
    secretAccessKey: string;
  };
}

export class LocalStackStorageAdapter implements StoragePort {
  private s3Client: S3Client;

  private bucket: string;

  constructor(config: LocalStackStorageConfig) {
    this.bucket = config.bucket;
    this.s3Client = new S3Client({
      endpoint: config.endpoint,
      region: config.region,
      credentials: {
        accessKeyId: config.credentials.accessKeyId,
        secretAccessKey: config.credentials.secretAccessKey,
      },
      forcePathStyle: true, // Required for LocalStack
    });
  }

  async getPresignedUrl(key: string, expirationSeconds = 604800): Promise<string> {
    const command = new GetObjectCommand({ Bucket: this.bucket, Key: key });
    return await getSignedUrl(this.s3Client, command, { expiresIn: expirationSeconds });
  }

  async putObject(params: StoragePutParams): Promise<{ key: string; etag: string }> {
    const metadata: Record<string, string> = { ...params.metadata };
    if (params.expirationDays) {
      metadata['expiration-days'] = String(params.expirationDays);
    }

    const command = new PutObjectCommand({
      Bucket: this.bucket,
      Key: params.key,
      Body: params.body,
      ContentType: params.contentType,
      Metadata: metadata,
      Tagging: params.tagging ? new URLSearchParams(params.tagging).toString() : undefined,
    });

    const response = await this.s3Client.send(command);
    return {
      key: params.key,
      etag: response.ETag || '',
    };
  }

  async getObjectMetadata(key: string): Promise<StorageObjectMetadata> {
    const command = new HeadObjectCommand({ Bucket: this.bucket, Key: key });
    const response = await this.s3Client.send(command);

    return {
      key,
      contentType: response.ContentType || 'application/octet-stream',
      contentLength: response.ContentLength || 0,
      lastModified: response.LastModified || new Date(),
      etag: response.ETag || '',
    };
  }

  async deleteObject(key: string): Promise<void> {
    const command = new DeleteObjectCommand({ Bucket: this.bucket, Key: key });
    await this.s3Client.send(command);
  }

  async deleteObjects(keys: string[]): Promise<void> {
    if (keys.length === 0) return;

    const command = new DeleteObjectsCommand({
      Bucket: this.bucket,
      Delete: {
        Objects: keys.map((key) => ({ Key: key })),
      },
    });

    await this.s3Client.send(command);
  }

  async listObjects(prefix: string, maxKeys = 1000): Promise<StorageObjectMetadata[]> {
    const command = new ListObjectsV2Command({
      Bucket: this.bucket,
      Prefix: prefix,
      MaxKeys: maxKeys,
    });

    const response = await this.s3Client.send(command);
    return (response.Contents || []).map((obj) => ({
      key: obj.Key || '',
      contentType: 'application/octet-stream',
      contentLength: obj.Size || 0,
      lastModified: obj.LastModified || new Date(),
      etag: obj.ETag || '',
    }));
  }

  async objectExists(key: string): Promise<boolean> {
    try {
      const command = new HeadObjectCommand({ Bucket: this.bucket, Key: key });
      await this.s3Client.send(command);
      return true;
    } catch (error: any) {
      if (error.name === 'NotFound' || error.$metadata?.httpStatusCode === 404) {
        return false;
      }
      throw error;
    }
  }
}
