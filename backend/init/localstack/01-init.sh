#!/bin/bash
# Initialize LocalStack S3 bucket for voice commentary storage

# Wait for LocalStack to be ready
until curl -s http://localhost:4566/health | grep -q '"services"'; do
  echo "Waiting for LocalStack to be ready..."
  sleep 2
done

# Create S3 bucket for voice files
awslocal s3 mb s3://wannabeats-voices --region us-east-1 || true

# Set bucket lifecycle policy for voice files (7-day expiry)
LIFECYCLE_POLICY=$(cat <<'EOF'
{
  "Rules": [
    {
      "Id": "DeleteOldVoiceFiles",
      "Status": "Enabled",
      "Expiration": {
        "Days": 7
      },
      "Filter": {
        "Prefix": "commentary/"
      }
    }
  ]
}
EOF
)

awslocal s3api put-bucket-lifecycle-configuration \
  --bucket wannabeats-voices \
  --lifecycle-configuration "$LIFECYCLE_POLICY" || true

echo "LocalStack initialization complete"
