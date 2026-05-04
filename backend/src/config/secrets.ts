import { SecretsManagerClient, GetSecretValueCommand } from '@aws-sdk/client-secrets-manager';

export async function loadSecretsFromAWS(): Promise<void> {
  const secretId = process.env.AWS_SECRETS_MANAGER_SECRET_ID;
  if (!secretId) return;

  try {
    const client = new SecretsManagerClient({ region: process.env.AWS_REGION || 'us-east-1' });
    const command = new GetSecretValueCommand({ SecretId: secretId });
    const resp = await client.send(command);
    if (resp.SecretString) {
      const parsed = JSON.parse(resp.SecretString);
      // Merge into process.env for existing keys
      for (const [k, v] of Object.entries(parsed)) {
        if (process.env[k] === undefined) process.env[k] = String(v);
      }
      // If the secrets JSON provides a KMS key id for refresh tokens, surface it explicitly
      if ((parsed as Record<string, unknown>).REFRESH_TOKEN_KMS_KEY_ID) {
        process.env.REFRESH_TOKEN_KMS_KEY_ID = String(
          (parsed as Record<string, unknown>).REFRESH_TOKEN_KMS_KEY_ID
        );
      }
      console.warn('✅ Loaded secrets from AWS Secrets Manager');
    }
  } catch (error) {
    console.error('Failed to load secrets from AWS Secrets Manager:', error);
  }
}
