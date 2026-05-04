import { describe, it, expect } from 'vitest';
import { encrypt, decrypt, generateKeyHex } from '../../../src/utils/crypto';

describe('crypto utils', () => {
  it('encrypt/decrypt roundtrip with generated key', () => {
    const key = generateKeyHex();
    expect(key).toHaveLength(64);

    const plaintext = 'super-secret-refresh-token-123';
    const encrypted = encrypt(plaintext, key);
    expect(typeof encrypted).toBe('string');
    expect(encrypted.split('.').length).toBe(3);

    const decrypted = decrypt(encrypted, key);
    expect(decrypted).toBe(plaintext);
  });

  it('decrypt throws on malformed payload', () => {
    const key = generateKeyHex();
    expect(() => decrypt('not-a-valid-payload', key)).toThrow();
  });
});
