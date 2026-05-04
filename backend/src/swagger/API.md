# API Reference Guide

For complete interactive API documentation with request/response models, visit **http://localhost:3000/api-docs** (Swagger UI).

This file is the mobile-facing contract summary used before frontend implementation.

## Base URLs (Local)

- HTTP API: `http://localhost:3000`
- Swagger: `http://localhost:3000/api-docs`
- WebSocket: `ws://localhost:3000`

## Authentication Contract

### 1) Start OAuth

- Method: `GET`
- Route: `/api/v1/auth/login`
- Response:

```json
{
	"authUrl": "https://accounts.spotify.com/authorize?..."
}
```

Notes:
- Route generates and caches OAuth state (`oauth:state:{state}`) with 10-minute TTL.
- If `code_challenge` query param is provided, PKCE challenge is cached by state.

### 2) Complete OAuth Callback

- Method: `POST`
- Route: `/api/v1/auth/callback`
- Body:

```json
{
	"code": "spotify_auth_code",
	"state": "state_from_login",
	"code_verifier": "optional_if_pkce"
}
```

- Success response:

```json
{
	"accessToken": "jwt",
	"expiresIn": 86400,
	"userId": "spotify_user_id",
	"spotifyProfile": {
		"id": "spotify_user_id",
		"displayName": "User",
		"email": "user@example.com",
		"country": "US",
		"externalUrls": {
			"spotify": "https://open.spotify.com/user/..."
		}
	}
}
```

### 3) Refresh JWT

- Method: `POST`
- Route: `/api/v1/auth/refresh`
- Body:

```json
{
	"refreshToken": "optional_fallback"
}
```

Notes:
- Backend prefers server-side stored Spotify refresh token when available.
- Client can provide fallback token only when needed.

### 4) Current User

- Method: `GET`
- Route: `/api/v1/auth/me`
- Header: `Authorization: Bearer <jwt>`

### 5) Logout

- Method: `POST`
- Route: `/api/v1/auth/logout`
- Header: `Authorization: Bearer <jwt>`

## WebSocket Contract

### Client -> Server events

1. `join:station`

```json
{ "userId": "u1", "stationId": "s1" }
```

2. `leave:station`

```json
{ "userId": "u1", "stationId": "s1" }
```

3. `playback:position`

```json
{ "userId": "u1", "stationId": "s1", "positionMs": 12345 }
```

4. `playback:trackchange`

```json
{ "userId": "u1", "stationId": "s1", "trackId": "t2", "previousTrackId": "t1" }
```

5. `reconnect:attempt`

```json
{ "userId": "u1", "stationId": "s1", "reconnectToken": "token" }
```

### Server -> Client events

1. `session:established`

```json
{
	"sessionId": "socket_id",
	"reconnectToken": "token",
	"hostId": "h1",
	"trackId": "t1",
	"positionMs": 0
}
```

2. `session:restored`

```json
{
	"sessionId": "socket_id",
	"reconnectToken": "token",
	"hostId": "h1",
	"trackId": "t1",
	"positionMs": 20000
}
```

3. `track:upcoming`

```json
{
	"trackId": "t2",
	"trackName": "Song",
	"artists": ["Artist"],
	"durationMs": 180000,
	"imageUrl": "https://...",
	"upcomingInMs": 20000,
	"commentaryUrl": "https://..."
}
```

4. `host:changed`

```json
{
	"fromHostId": "h1",
	"toHostId": "h2",
	"transitionMs": 175000,
	"commentaryUrl": "https://...",
	"commentaryDurationMs": 12000
}
```

5. `error`

```json
{ "message": "Failed to join station" }
```

## User Preferences Contract

### 1) Get Current Preferences

- Method: `GET`
- Route: `/api/v1/user/preferences`
- Header: `Authorization: Bearer <jwt>`

- Success response:

```json
{
	"id": "pref_123",
	"userId": "u1",
	"genres": ["indie", "alt-pop"],
	"artists": ["Artist A", "Artist B"],
	"moods": ["focus", "chill"],
	"tonePreference": "conversational",
	"energyPreference": "balanced",
	"hostAffinity": ["host_morning"],
	"excludeArtists": ["Artist X"],
	"excludeGenres": ["metal"],
	"excludeTopics": ["politics"],
	"createdAt": "2023-01-01T00:00:00.000Z",
	"updatedAt": "2023-01-01T00:00:00.000Z"
}
```

### 2) Update Preferences

- Method: `PUT`
- Route: `/api/v1/user/preferences`
- Header: `Authorization: Bearer <jwt>`
- Body (normalized shape):

```json
{
	"genres": ["indie", "electronic"],
	"artists": ["Artist A"],
	"moods": ["energetic"],
	"tonePreference": "witty",
	"energyPreference": "energetic",
	"hostAffinity": ["host_evening"],
	"excludeArtists": ["Artist Y"],
	"excludeGenres": ["country"],
	"excludeTopics": ["hard-news"]
}
```

Notes:
- Backend also accepts legacy aliases for compatibility (`favoriteGenres`, `favoriteTones`, `energyLevel`, `exclusiveHosts`, `dontPlayArtists`, `dontPlayGenres`) and normalizes them to the fields above.

## CORS and Local Dev Notes

- Express CORS allows configured origins; defaults to `*` when no allowlist is built.
- Socket.io is configured with permissive CORS in local setup.

## Frontend Readiness Link

See `backend/FRONTEND_READINESS.md` for the pre-implementation gate checklist.
