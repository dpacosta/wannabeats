import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';

import { encryptWithKms, decryptWithKms, looksLikeKmsPayload } from '../../../src/utils/kmsCrypto';

// Mock the KMS client module used by our helper
vi.mock('@aws-sdk/client-kms', () => ({
  KMSClient: class {
    async send(cmd: any) {
      const name = cmd.constructor?.name || '';
      if (name === 'GenerateDataKeyCommand') {
        // Return a 32-byte plaintext key and a fake ciphertext blob
        return {
          Plaintext: new Uint8Array(Buffer.from('k'.repeat(32))),
          CiphertextBlob: Buffer.from('fake-ciphertext'),
        };
      }

      if (name === 'DecryptCommand') {
        // Return the same plaintext key for decrypt
        return {
          Plaintext: new Uint8Array(Buffer.from('k'.repeat(32))),
        };
      }

      return {};
    }
  },
  GenerateDataKeyCommand: class {},
  DecryptCommand: class {},
}));

describe('kmsCrypto helpers (mocked KMS)', () => {
  it('looksLikeKmsPayload recognizes formatted payload', () => {
    const fake = 'YWJj.aa.bb.cc'; // four parts
    expect(looksLikeKmsPayload(fake)).toBe(true);
    expect(looksLikeKmsPayload('not.enough.parts')).toBe(false);
  });

  it('encryptWithKms returns kms-prefixed payload and decryptWithKms recovers plaintext', async () => {
    const plaintext = 'refresh-token-xyz';

    const encrypted = await encryptWithKms(plaintext, 'alias/test-key');
    // encrypted format: <kmsCiphertextBase64>.<ivHex>.<tagHex>.<encryptedHex>
    expect(typeof encrypted).toBe('string');
    const parts = encrypted.split('.');
    expect(parts.length).toBe(4);

    // Decrypt should return original plaintext (our mocked DecryptCommand returns same key)
    const decrypted = await decryptWithKms(encrypted);
    expect(decrypted).toBe(plaintext);
  });
});
