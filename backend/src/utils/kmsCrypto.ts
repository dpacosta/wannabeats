import { KMSClient, GenerateDataKeyCommand, DecryptCommand } from '@aws-sdk/client-kms';
import crypto from 'crypto';

const ALGORITHM = 'aes-256-gcm';

function encryptWithDataKey(text: string, keyBuffer: Buffer) {
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv(ALGORITHM, keyBuffer, iv);
  const encrypted = Buffer.concat([cipher.update(text, 'utf8'), cipher.final()]);
  const tag = cipher.getAuthTag();
  return `${iv.toString('hex')}.${tag.toString('hex')}.${encrypted.toString('hex')}`;
}

function decryptWithDataKey(payloadParts: string[], keyBuffer: Buffer) {
  const iv = Buffer.from(payloadParts[1], 'hex');
  const tag = Buffer.from(payloadParts[2], 'hex');
  const encrypted = Buffer.from(payloadParts[3], 'hex');
  const decipher = crypto.createDecipheriv(ALGORITHM, keyBuffer, iv);
  decipher.setAuthTag(tag);
  const decrypted = Buffer.concat([decipher.update(encrypted), decipher.final()]);
  return decrypted.toString('utf8');
}

export async function encryptWithKms(plaintext: string, kmsKeyId?: string): Promise<string> {
  const keyId = kmsKeyId || process.env.REFRESH_TOKEN_KMS_KEY_ID || process.env.AWS_KMS_KEY_ID;
  if (!keyId) throw new Error('KMS key id not configured');

  const client = new KMSClient({ region: process.env.AWS_REGION || 'us-east-1' });
  const cmd = new GenerateDataKeyCommand({ KeyId: keyId, KeySpec: 'AES_256' });
  const resp = await client.send(cmd);
  if (!resp.Plaintext || !resp.CiphertextBlob) throw new Error('KMS generate data key failed');

  const dataKey = Buffer.from(resp.Plaintext);
  const encrypted = encryptWithDataKey(plaintext, dataKey);
  const kmsCiphertextB64 = Buffer.from(resp.CiphertextBlob).toString('base64');
  // Format: <kmsCiphertextBase64>.<ivHex>.<tagHex>.<encryptedHex>
  return `${kmsCiphertextB64}.${encrypted}`;
}

export async function decryptWithKms(payload: string): Promise<string> {
  const parts = payload.split('.');
  // expected parts: [kmsCiphertextBase64, ivHex, tagHex, encryptedHex]
  if (parts.length !== 4) throw new Error('Invalid KMS encrypted payload');

  const kmsCiphertext = Buffer.from(parts[0], 'base64');
  const client = new KMSClient({ region: process.env.AWS_REGION || 'us-east-1' });
  const cmd = new DecryptCommand({ CiphertextBlob: kmsCiphertext });
  const resp = await client.send(cmd);
  if (!resp.Plaintext) throw new Error('KMS decrypt failed');

  const dataKey = Buffer.from(resp.Plaintext);
  return decryptWithDataKey(parts, dataKey);
}

export function looksLikeKmsPayload(payload: string) {
  return typeof payload === 'string' && payload.split('.').length === 4;
}
