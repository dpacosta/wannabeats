/**
 * @swagger
 * components:
 *   securitySchemes:
 *     BearerAuth:
 *       type: http
 *       scheme: bearer
 *       bearerFormat: JWT
 *   schemas:
 *     Station:
 *       type: object
 *       properties:
 *         id:
 *           type: string
 *         name:
 *           type: string
 *         description:
 *           type: string
 *         genre:
 *           type: string
 *         vibe:
 *           type: string
 *         mood:
 *           type: string
 *         userId:
 *           type: string
 *         createdAt:
 *           type: string
 *           format: date-time
 *         updatedAt:
 *           type: string
 *           format: date-time
 *       required:
 *         - id
 *         - name
 *
 *     Host:
 *       type: object
 *       properties:
 *         id:
 *           type: string
 *           description: Unique identifier for the host
 *         name:
 *           type: string
 *           description: Host display name
 *         bio:
 *           type: string
 *           description: Host biography or background
 *         tone:
 *           type: string
 *           description: Communication tone (friendly, professional, casual, energetic, etc.)
 *         vocabulary:
 *           type: string
 *           description: Vocabulary style (conversational, technical, slang, etc.)
 *         catchphrases:
 *           type: array
 *           items:
 *             type: string
 *           description: Host's signature phrases and catchphrases
 *         topics:
 *           type: array
 *           items:
 *             type: string
 *           description: Topics the host specializes in
 *         voiceId:
 *           type: string
 *           description: ElevenLabs voice profile ID for text-to-speech synthesis
 *         createdBy:
 *           type: string
 *           description: User ID of the host creator
 *         createdAt:
 *           type: string
 *           format: date-time
 *           description: Timestamp when host was created
 *         updatedAt:
 *           type: string
 *           format: date-time
 *           description: Timestamp of last update
 *         voice:
 *           type: object
 *           description: Voice profile associated with this host
 *       required:
 *         - id
 *         - name
 *
 *     HostSchedule:
 *       type: object
 *       description: Schedule entry for a host on a specific program and day
 *       properties:
 *         id:
 *           type: string
 *           description: Unique identifier for the schedule entry
 *         hostId:
 *           type: string
 *           description: ID of the host
 *         programId:
 *           type: string
 *           description: Program identifier (e.g., morning-drive, afternoon-show, evening-wind-down)
 *         dayOfWeek:
 *           type: integer
 *           minimum: 0
 *           maximum: 6
 *           description: Day of week (0=Sunday, 1=Monday, ..., 6=Saturday)
 *         startHour:
 *           type: integer
 *           minimum: 0
 *           maximum: 23
 *           description: Start hour in 24-hour format
 *         endHour:
 *           type: integer
 *           minimum: 0
 *           maximum: 24
 *           description: End hour in 24-hour format
 *         createdAt:
 *           type: string
 *           format: date-time
 *           description: Timestamp when schedule was created
 *         updatedAt:
 *           type: string
 *           format: date-time
 *           description: Timestamp of last update
 *       required:
 *         - id
 *         - hostId
 *         - programId
 *         - dayOfWeek
 *         - startHour
 *         - endHour
 *
 *     Track:
 *       type: object
 *       properties:
 *         id:
 *           type: string
 *         name:
 *           type: string
 *         artist:
 *           type: string
 *         albumId:
 *           type: string
 *         score:
 *           type: number
 *           minimum: 0
 *           maximum: 1
 *       required:
 *         - id
 *         - name
 *         - artist
 *
 *     PlaylistResponse:
 *       type: object
 *       properties:
 *         stationId:
 *           type: string
 *         userId:
 *           type: string
 *         tracks:
 *           type: array
 *           items:
 *             $ref: '#/components/schemas/Track'
 *         metadata:
 *           type: object
 *           properties:
 *             generatedAt:
 *               type: string
 *               format: date-time
 *             totalTracks:
 *               type: integer
 *             averageScore:
 *               type: number
 *
 *     UserPreferences:
 *       type: object
 *       properties:
 *         userId:
 *           type: string
 *         genres:
 *           type: array
 *           items:
 *             type: string
 *         artists:
 *           type: array
 *           items:
 *             type: string
 *         moods:
 *           type: array
 *           items:
 *             type: string
 *         tonePreference:
 *           type: string
 *           nullable: true
 *         energyPreference:
 *           type: string
 *           enum: [chill, balanced, energetic]
 *         hostAffinity:
 *           type: array
 *           items:
 *             type: string
 *         excludeArtists:
 *           type: array
 *           items:
 *             type: string
 *         excludeGenres:
 *           type: array
 *           items:
 *             type: string
 *         excludeTopics:
 *           type: array
 *           items:
 *             type: string
 *       required:
 *         - userId
 *
 *     Error:
 *       type: object
 *       properties:
 *         error:
 *           type: string
 *         message:
 *           type: string
 *       required:
 *         - error
 */
export const swaggerSchemas = {};
