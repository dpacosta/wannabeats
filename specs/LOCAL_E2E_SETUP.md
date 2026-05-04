# E2E Testing Setup (Pixel 5 + Cloud Staging Environment)

Goal: run end-to-end tests on a real Android Pixel 5 against a dedicated cloud staging
environment, so the test conditions match production as closely as possible before any
production deployment.

This document covers **staging only**. Production deployment is covered separately in
`spec/A1_PRODUCTION_BASELINE_RUNBOOK.md`.

---

## What you will have at the end

```
Pixel 5 (real device, Wi-Fi)
        │  HTTPS + WSS
        ▼
Cloud staging backend  (separate AWS environment from production)
        │
        ├── RDS Postgres  (staging instance)
        ├── ElastiCache Redis  (staging instance)
        └── S3 + CloudFront  (staging bucket)
        │
        └── External API calls →  Spotify (auth + catalog)
                                   Anthropic Claude (commentary text)
                                   ElevenLabs (TTS audio)
```

**Staging vs production isolation:**

| Resource | Staging | Production |
|---|---|---|
| ECS cluster | `wannabeats-staging` | `wannabeats-prod` |
| RDS identifier | `wannabeats-staging-postgres` | `wannabeats-prod-postgres` |
| Redis group | `wannabeats-staging-redis` | `wannabeats-prod-redis` |
| S3 bucket | `wannabeats-staging-audio-assets` | `wannabeats-prod-audio-assets` |
| API domain | `staging-api.wannabeats.app` | `api.wannabeats.app` |
| Spotify redirect URI | `https://staging-api.wannabeats.app/api/v1/auth/callback` | `https://api.wannabeats.app/api/v1/auth/callback` |
| Mobile `.env` file | `.env.staging` | `.env.prod` |

---

## 0) Prerequisite tooling

Verify you have Docker installed:

```bash
docker --version      # for building APK in container
docker ps             # quick sanity check
```

---

## 1) Third-party API setup (one-time)

### 1.1 Spotify Developer App

Spotify is required for OAuth login and music catalog access. You need **one Spotify app**
that has both the staging and production redirect URIs registered.

1. Go to https://developer.spotify.com/dashboard and log in.
2. Click **Create app** (or reuse an existing one).
   - App name: `WannaBeats` (or any name)
   - APIs to use: check **Web API**
3. Under **Redirect URIs**, add all four:
   - `https://staging-api.wannabeats.app/api/v1/auth/callback` (staging backend token exchange)
   - `https://api.wannabeats.app/api/v1/auth/callback` (production backend token exchange)
   - `com.wannabeats.app://oauth-callback` (mobile deep-link callback, same for both envs)
4. Save, then go to **Settings** and copy:
   - **Client ID** → `SPOTIFY_CLIENT_ID`
   - **Client Secret** → `SPOTIFY_CLIENT_SECRET`

> The backend redirect URI is what gets sent to Spotify during OAuth token exchange.
> The `com.wannabeats.app://oauth-callback` deep-link is what `flutter_web_auth_2` listens for
> on the device side to receive the OAuth code. Both must be registered.

### 1.2 Anthropic (Claude) API key

Required for AI commentary text generation.

1. Go to https://console.anthropic.com.
2. Navigate to **API Keys** → **Create Key**.
3. Copy the key → `CLAUDE_API_KEY`.

Commentary generation costs roughly $0.0015 per request.

### 1.3 ElevenLabs API key

Required for text-to-speech synthesis of commentary audio.

1. Go to https://elevenlabs.io and create an account.
2. Navigate to **Profile** → **API Key** and copy it → `ELEVENLABS_API_KEY`.
3. From **Voices** → **Voice Library**, pick or clone a voice and copy its ID →
   `ELEVENLABS_VOICE_ID`.

---

## 2) Cloud staging environment

The staging environment is provisioned the same way as production but with `staging` in
all resource names. Follow `spec/A1_PRODUCTION_BASELINE_RUNBOOK.md` with these
substitutions:

```bash
export ENV_NAME=staging
# Everything else (APP_NAME, AWS_REGION, AWS_PROFILE) stays the same
```

This automatically produces:
- ECS cluster: `wannabeats-staging`
- RDS identifier: `wannabeats-staging-postgres`
- Redis group: `wannabeats-staging-redis`
- S3 bucket: `wannabeats-staging-audio-assets`

Staging-specific recommendations:
- Use smaller/cheaper instance types (e.g. RDS `db.t3.micro`, single-AZ, Redis single node).
- Deletion protection on RDS is optional for staging.
- Use the same ECR repository as production but with a different image tag convention
  (e.g. `staging-<commit-sha>`).

### 2.1 Staging backend environment variables

The secrets stored in AWS Secrets Manager for staging should include:

```
SPOTIFY_CLIENT_ID=<same as production, single Spotify app>
SPOTIFY_CLIENT_SECRET=<same as production>
SPOTIFY_REDIRECT_URI=https://staging-api.wannabeats.app/api/v1/auth/callback
CLAUDE_API_KEY=<your anthropic key>
ELEVENLABS_API_KEY=<your elevenlabs key>
ELEVENLABS_VOICE_ID=<your voice id>
JWT_SECRET=<a different secret from production>
DATABASE_URL=<staging RDS connection string>
REDIS_URL=<staging ElastiCache connection string>
S3_BUCKET=wannabeats-staging-audio-assets
CLOUDFRONT_DOMAIN=<staging cloudfront domain>
NODE_ENV=production
```

### 2.2 Staging domain

Point `staging-api.wannabeats.app` to the staging ALB via Route 53, with its own ACM
certificate. The process is identical to section 1.5 in `A1_PRODUCTION_BASELINE_RUNBOOK.md`.

Validate staging is up:

```bash
curl -i https://staging-api.wannabeats.app/api/v1/health
```

Expected: HTTP `200`.

---

## 3) Pixel 5 device setup

No special setup needed—the Pixel 5 works out of the box for LocalSend transfer.

The only requirement is that it's on the same Wi-Fi network as your Mac.

---

## 4) Mobile environment file for staging

`mobile/.env.staging` already exists. Update it to point to your staging backend:

```dotenv
APP_ENV=staging
API_BASE_URL=https://staging-api.wannabeats.app
SOCKET_BASE_URL=wss://staging-api.wannabeats.app
SPOTIFY_REDIRECT_URI=com.wannabeats.app://oauth-callback
LOG_LEVEL=debug
```

> `com.wannabeats.app://oauth-callback` does not change between environments — it is the
> deep-link scheme the app registers on the device.

---

## 5) Build APK in Docker container

This approach builds the release APK in an isolated Docker container, eliminating local
Flutter/Android SDK setup and producing a reproducible build artifact.

### 5.1 Dockerfile setup (one-time)

Create `mobile/Dockerfile.apk` in your project:

```dockerfile
FROM cirrusci/flutter:latest

WORKDIR /app

# Copy mobile directory
COPY . /app

# Install dependencies
RUN flutter pub get

# Build release APK
RUN flutter build apk \
  --release \
  --dart-define=FLUTTER_APP_ENV=staging
```

### 5.2 Build and extract APK

```bash
# Build the APK in Docker
docker build -f mobile/Dockerfile.apk -t wannabeats-apk-builder:latest mobile/

# Extract the APK to your host machine (creates ./apk-output/ directory)
mkdir -p apk-output
docker run --rm \
  -v "$(pwd)/apk-output:/app/output" \
   wannabeats-apk-builder:latest \
  cp build/app/outputs/flutter-apk/app-release.apk /app/output/app-release.apk

# Verify the APK was extracted
ls -lh apk-output/app-release.apk
```

The APK is now ready for transfer to your Pixel 5.

---

## 6) Transfer APK to Pixel 5 via LocalSend (Wi-Fi)

### 6.1 Install LocalSend on both devices (one-time)

LocalSend is a lightweight, open-source file transfer app that works over local Wi-Fi
without internet or cloud accounts.

**On your Mac:**
1. Download from https://localsend.org or install via Homebrew:
   ```bash
   brew install localsend
   ```
2. Launch LocalSend.

**On Pixel 5:**
1. Open Google Play Store.
2. Search for **LocalSend** and install (by Tomas Popel).
3. Open LocalSend on the phone.

### 6.2 Ensure both devices are on the same Wi-Fi network

1. Pixel 5: Go to **Settings → Network & Internet → Wi-Fi**, connect to your home or
   office Wi-Fi.
2. Mac: Verify it's on the same Wi-Fi network.

Both devices should appear in each other's LocalSend device list within 10–15 seconds.

### 6.3 Transfer the APK

1. **On your Mac**, open LocalSend using the Finder shortcut or the app.
2. **Locate the Pixel 5** in the device list. It will show as something like
   `Pixel 5 (Android)`.
3. Tap to expand the device, then click **Send**.
4. Select the APK:
   ```bash
   apk-output/app-release.apk
   ```
5. On the Pixel 5, **LocalSend** will show a notification. Tap **Accept** to receive.
6. Once transferred, the APK is stored in the phone's **Downloads** folder.

### 6.4 Install the APK on Pixel 5

1. **On Pixel 5**, open **Files** app (or **My Files**).
2. Navigate to **Downloads**.
3. Tap the **app-release.apk** file.
4. Tap **Install** when the system prompts.
5. Once installed, the app appears on your home screen or in the app drawer.

If you see "Install blocked" or "Cannot verify developer":
- Go to **Settings → Apps → Special app access → Install unknown apps**.
- Enable **Files** (or whichever app you used to open the APK).
- Try installing again.

---

## 7) End-to-end smoke walkthrough

With the Pixel 5 running the app pointed at staging, perform this sequence:

1. **Login**: tap "Login with Spotify" → WebView opens → log in → app receives callback
   and stores a JWT.
2. **Stations list**: stations screen loads. If empty, create one.
3. **Create station**: tap FAB → fill in name → select a host → save.
4. **Join station**: tap a station → playback screen appears with track metadata.
5. **Commentary**: wait for a host transition — commentary audio should play.
6. **Network drop**: toggle airplane mode for 5 seconds → re-enable → app should
   reconnect and restore session automatically.

If commentary falls back silently (no audio), check staging backend logs for LLM or TTS
errors — the app will continue playback without crashing.

---

## 8) Validation checklist

- [ ] Docker is installed and can build the APK.
- [ ] `curl -i https://staging-api.wannabeats.app/api/v1/health` returns 200.
- [ ] ECS staging service stable (`runningCount == desiredCount`).
- [ ] RDS staging Postgres available with backups enabled.
- [ ] ElastiCache staging Redis available.
- [ ] Mobile `.env.staging` is configured with correct staging URLs.
- [ ] APK built successfully in Docker and extracted to `apk-output/app-release.apk`.
- [ ] Pixel 5 is on the same Wi-Fi network as your Mac.
- [ ] LocalSend can see Pixel 5 in device list.
- [ ] APK successfully transferred and installed on Pixel 5.
- [ ] App launches on Pixel 5 and reaches login screen.
- [ ] Spotify OAuth completes and app reaches stations screen.
- [ ] Station can be created and joined.
- [ ] Playback screen shows track name and artist.
- [ ] Host transition fires and commentary plays (or falls back silently).
- [ ] Session recovers after airplane mode toggle.

All items checked = staging E2E gate passed. Safe to proceed to production deployment.

---

## 9) Common failure modes

**Spotify OAuth fails with "redirect_uri mismatch"**
- Confirm `https://staging-api.wannabeats.app/api/v1/auth/callback` is registered in the
  Spotify Developer Dashboard.
- Confirm `SPOTIFY_REDIRECT_URI` in the staging backend secrets matches exactly.

**App cannot reach staging backend**
- `https://` is required on a real device — plain `http://` will be blocked by Android's
  network security policy for non-localhost addresses.
- Confirm staging domain DNS and TLS are configured (section 2.2).

**ElevenLabs or Claude errors in staging backend logs**
- Verify the API keys in staging AWS Secrets Manager are correct.
- Commentary will fall back gracefully — playback continues without audio.

**Playback screen is blank / no stations**
- Run the seed script against the staging database:
  ```bash
  DATABASE_URL='<staging-rds-url>' npm run seed:dev
  ```
- Or create a station manually through the app.

**Staging and production diverge over time**
- Always deploy the same image tag to staging first, then promote to production.
- Use separate ECS task definition revisions per environment but the same ECR repository.

**Docker APK build fails**
- Verify Docker is running: `docker --version`.
- Check available disk space: `docker system df`.
- If the build hangs, increase Docker memory limits (Settings → Resources on Mac).
- Rebuild without cache: `docker build --no-cache -f mobile/Dockerfile.apk -t wannabeats-apk-builder:latest mobile/`.

**LocalSend does not show Pixel 5**
- Verify both devices are on the same Wi-Fi network (check `Settings → Network` on Pixel 5).
- Restart LocalSend on both devices.
- Check firewall rules: LocalSend uses mDNS/Bonjour (UDP 5353) and TCP port range 53317–53320.
  Temporarily disable Mac firewall (System Preferences → Security & Privacy) to test.
- If still not visible, toggle Wi-Fi off and back on on both devices.

**APK installation fails: "Cannot verify developer"**
- Go to **Settings → Apps → Special app access → Install unknown apps** on Pixel 5.
- Enable the app you used to open the APK (usually **Files** or **Downloads**).
- Retry the install.

**APK installs but app crashes on launch**
- Check that `.env.staging` in `mobile/` has the correct staging backend URL.
- Rebuild the APK with the correct `FLUTTER_APP_ENV=staging` flag.
- Clear app data on Pixel 5: **Settings → Apps → WannaBeats → Storage & cache → Clear all data**.
- Reinstall the APK.
