/* eslint-disable no-console */
const { PrismaClient } = require('@prisma/client')

const prisma = new PrismaClient()

async function ensureHost(hostDef) {
  let host = await prisma.host.findFirst({ where: { name: hostDef.name } })
  if (!host) {
    host = await prisma.host.create({
      data: {
        name: hostDef.name,
        description: hostDef.description,
      },
    })
  } else {
    host = await prisma.host.update({
      where: { id: host.id },
      data: { description: hostDef.description },
    })
  }

  await prisma.hostPersonalityConfig.deleteMany({ where: { hostId: host.id } })
  await prisma.hostVoiceProfile.deleteMany({ where: { hostId: host.id } })

  await prisma.hostPersonalityConfig.create({
    data: {
      hostId: host.id,
      tone: hostDef.tone,
      vocabulary: hostDef.vocabulary,
      catchphrases: hostDef.catchphrases,
      topics: hostDef.topics,
      stylePrompt: hostDef.stylePrompt,
    },
  })

  await prisma.hostVoiceProfile.create({
    data: {
      hostId: host.id,
      voiceId: hostDef.voiceId,
      voiceName: hostDef.voiceName,
      stability: 0.75,
      similarityBoost: 0.85,
    },
  })

  return host
}

async function ensureStation(ownerId) {
  let station = await prisma.station.findFirst({
    where: {
      ownerId,
      name: 'WannaBeats Demo Station',
    },
  })

  if (!station) {
    station = await prisma.station.create({
      data: {
        ownerId,
        name: 'WannaBeats Demo Station',
        description: 'Demo station used for frontend integration and UI development.',
        theme: 'chill',
        isPublic: true,
      },
    })
  } else {
    station = await prisma.station.update({
      where: { id: station.id },
      data: {
        description: 'Demo station used for frontend integration and UI development.',
        theme: 'chill',
        isPublic: true,
      },
    })
  }

  return station
}

async function main() {
  const demoUser = await prisma.user.upsert({
    where: { spotifyId: 'demo_spotify_user_001' },
    update: {
      displayName: 'Demo Listener',
      email: 'demo.listener@wannabeats.local',
      profileImage: 'https://placehold.co/256x256/png',
    },
    create: {
      spotifyId: 'demo_spotify_user_001',
      displayName: 'Demo Listener',
      email: 'demo.listener@wannabeats.local',
      profileImage: 'https://placehold.co/256x256/png',
    },
  })

  await prisma.userPreference.upsert({
    where: { userId: demoUser.id },
    update: {
      genres: ['lofi', 'indie', 'electronic'],
      artists: ['Bonobo', 'Tycho', 'ODESZA'],
      moods: ['chill', 'focused'],
      weights: {
        genre: 0.25,
        collaborative: 0.25,
        mood: 0.2,
        context: 0.15,
        diversity: 0.15,
      },
      enableCollaborative: true,
    },
    create: {
      userId: demoUser.id,
      genres: ['lofi', 'indie', 'electronic'],
      artists: ['Bonobo', 'Tycho', 'ODESZA'],
      moods: ['chill', 'focused'],
      weights: {
        genre: 0.25,
        collaborative: 0.25,
        mood: 0.2,
        context: 0.15,
        diversity: 0.15,
      },
      enableCollaborative: true,
    },
  })

  const hosts = await Promise.all([
    ensureHost({
      name: 'Ari Nova',
      description: 'Warm, upbeat host focused on transitions and music storytelling.',
      tone: 'energetic',
      vocabulary: ['vibe', 'momentum', 'groove'],
      catchphrases: ['Let us keep this energy rolling.', 'Here comes your next favorite track.'],
      topics: ['music trivia', 'artist stories', 'playlist energy'],
      stylePrompt: 'You are Ari Nova, a concise and energetic radio host with smooth transitions.',
      voiceId: 'demo_voice_ari',
      voiceName: 'Ari Voice',
    }),
    ensureHost({
      name: 'Milo Hart',
      description: 'Calm, reflective host ideal for evening and focus sessions.',
      tone: 'calm',
      vocabulary: ['atmosphere', 'texture', 'flow'],
      catchphrases: ['Settle in for this one.', 'Let this next track breathe.'],
      topics: ['mood curation', 'late-night listening', 'acoustic details'],
      stylePrompt: 'You are Milo Hart, a calm host who speaks briefly with a thoughtful tone.',
      voiceId: 'demo_voice_milo',
      voiceName: 'Milo Voice',
    }),
  ])

  const station = await ensureStation(demoUser.id)

  await prisma.stationFollow.upsert({
    where: {
      userId_stationId: {
        userId: demoUser.id,
        stationId: station.id,
      },
    },
    update: {},
    create: {
      userId: demoUser.id,
      stationId: station.id,
    },
  })

  for (const host of hosts) {
    await prisma.stationHost.upsert({
      where: {
        stationId_hostId: {
          stationId: station.id,
          hostId: host.id,
        },
      },
      update: {
        startHour: host.name === 'Ari Nova' ? 8 : 18,
        endHour: host.name === 'Ari Nova' ? 17 : 23,
        daysOfWeek: [1, 2, 3, 4, 5, 6, 0],
        priority: host.name === 'Ari Nova' ? 50 : 60,
      },
      create: {
        stationId: station.id,
        hostId: host.id,
        startHour: host.name === 'Ari Nova' ? 8 : 18,
        endHour: host.name === 'Ari Nova' ? 17 : 23,
        daysOfWeek: [1, 2, 3, 4, 5, 6, 0],
        priority: host.name === 'Ari Nova' ? 50 : 60,
      },
    })
  }

  await prisma.track.upsert({
    where: { spotifyId: 'demo_spotify_track_001' },
    update: {
      name: 'Night Drive Signals',
      artists: ['Demo Artist'],
      album: 'Frontend Fixtures',
      durationMs: 180000,
      energy: 0.62,
      valence: 0.58,
      danceability: 0.71,
      tempo: 118,
    },
    create: {
      spotifyId: 'demo_spotify_track_001',
      name: 'Night Drive Signals',
      artists: ['Demo Artist'],
      album: 'Frontend Fixtures',
      imageUrl: 'https://placehold.co/512x512/png',
      previewUrl: 'https://example.com/demo-preview-1.mp3',
      durationMs: 180000,
      energy: 0.62,
      valence: 0.58,
      danceability: 0.71,
      tempo: 118,
    },
  })

  await prisma.track.upsert({
    where: { spotifyId: 'demo_spotify_track_002' },
    update: {
      name: 'Neon Drift',
      artists: ['Demo Artist Two'],
      album: 'Frontend Fixtures',
      durationMs: 192000,
      energy: 0.68,
      valence: 0.52,
      danceability: 0.74,
      tempo: 122,
    },
    create: {
      spotifyId: 'demo_spotify_track_002',
      name: 'Neon Drift',
      artists: ['Demo Artist Two'],
      album: 'Frontend Fixtures',
      imageUrl: 'https://placehold.co/512x512/png',
      previewUrl: 'https://example.com/demo-preview-2.mp3',
      durationMs: 192000,
      energy: 0.68,
      valence: 0.52,
      danceability: 0.74,
      tempo: 122,
    },
  })

  await prisma.generatedPlaylist.create({
    data: {
      stationId: station.id,
      tracks: ['demo_spotify_track_001', 'demo_spotify_track_002'],
      mood: 'chill',
      context: { time: 'evening', source: 'seed' },
      expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
    },
  })

  console.log('Demo seed complete:')
  console.log(`- userId: ${demoUser.id}`)
  console.log(`- stationId: ${station.id}`)
  console.log(`- hosts: ${hosts.map((h) => h.name).join(', ')}`)
}

main()
  .catch((error) => {
    console.error('Seed failed:', error)
    process.exitCode = 1
  })
  .finally(async () => {
    await prisma.$disconnect()
  })
