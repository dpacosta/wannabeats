/**
 * @swagger
 * /api/v1/hosts:
 *   get:
 *     summary: List all hosts
 *     tags:
 *       - Hosts
 *     description: Retrieve all available hosts with optional pagination
 *     parameters:
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 50
 *           maximum: 100
 *         description: Maximum number of hosts to return
 *       - in: query
 *         name: offset
 *         schema:
 *           type: integer
 *           default: 0
 *         description: Number of hosts to skip
 *     responses:
 *       200:
 *         description: List of all hosts
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Host'
 *                 pagination:
 *                   type: object
 *                   properties:
 *                     total:
 *                       type: integer
 *                     limit:
 *                       type: integer
 *                     offset:
 *                       type: integer
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 *   post:
 *     summary: Create new host with personality configuration
 *     tags:
 *       - Hosts
 *     security:
 *       - BearerAuth: []
 *     description: Create a new host with personality traits, tone, and voice profile
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *                 description: Host display name
 *               bio:
 *                 type: string
 *                 description: Host biography or description
 *               tone:
 *                 type: string
 *                 description: Host tone (e.g., friendly, professional, casual, energetic)
 *               vocabulary:
 *                 type: string
 *                 description: Vocabulary style (e.g., conversational, technical, slang)
 *               catchphrases:
 *                 type: array
 *                 items:
 *                   type: string
 *                 description: Host catchphrases or signature phrases
 *               topics:
 *                 type: array
 *                 items:
 *                   type: string
 *                 description: Topics the host specializes in
 *               voiceId:
 *                 type: string
 *                 description: ElevenLabs voice profile ID for this host
 *             required:
 *               - name
 *     responses:
 *       201:
 *         description: Host created successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Host'
 *       400:
 *         description: Missing required fields
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 * /api/v1/hosts/{hostId}:
 *   get:
 *     summary: Get host details
 *     tags:
 *       - Hosts
 *     description: Retrieve detailed information about a specific host
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *     responses:
 *       200:
 *         description: Host details
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Host'
 *       404:
 *         description: Host not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 *   put:
 *     summary: Update host personality configuration
 *     tags:
 *       - Hosts
 *     security:
 *       - BearerAuth: []
 *     description: Update personality traits, tone, and other attributes of a host. Only the creator can update.
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *                 description: Host display name
 *               bio:
 *                 type: string
 *                 description: Host biography
 *               tone:
 *                 type: string
 *                 description: Communication tone
 *               vocabulary:
 *                 type: string
 *                 description: Vocabulary style
 *               catchphrases:
 *                 type: array
 *                 items:
 *                   type: string
 *                 description: Signature phrases
 *               topics:
 *                 type: array
 *                 items:
 *                   type: string
 *                 description: Specialty topics
 *     responses:
 *       200:
 *         description: Host updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Host'
 *       403:
 *         description: Forbidden - only creator can update
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Host not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 *   delete:
 *     summary: Delete host
 *     tags:
 *       - Hosts
 *     security:
 *       - BearerAuth: []
 *     description: Remove a host from the system. Only the creator can delete.
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *     responses:
 *       200:
 *         description: Host deleted successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *       403:
 *         description: Forbidden - only creator can delete
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Host not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 * /api/v1/hosts/{hostId}/schedule:
 *   get:
 *     summary: Get host broadcast schedule
 *     tags:
 *       - Hosts
 *     description: Retrieve the broadcast schedule for a specific host across all programs
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *     responses:
 *       200:
 *         description: Host schedule details
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 hostId:
 *                   type: string
 *                 schedules:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/HostSchedule'
 *       404:
 *         description: Host not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 *   post:
 *     summary: Create or update host broadcast schedule
 *     tags:
 *       - Hosts
 *     security:
 *       - BearerAuth: []
 *     description: Schedule a host for specific days and hours on a program. Updates existing schedule if already exists.
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               programId:
 *                 type: string
 *                 description: Program identifier (e.g., morning-drive, afternoon-show)
 *               dayOfWeek:
 *                 type: integer
 *                 minimum: 0
 *                 maximum: 6
 *                 description: Day of week (0=Sunday, 6=Saturday)
 *               startHour:
 *                 type: integer
 *                 minimum: 0
 *                 maximum: 23
 *                 description: Start hour (24-hour format)
 *               endHour:
 *                 type: integer
 *                 minimum: 0
 *                 maximum: 24
 *                 description: End hour (24-hour format, must be greater than startHour)
 *             required:
 *               - programId
 *               - dayOfWeek
 *               - startHour
 *               - endHour
 *     responses:
 *       201:
 *         description: Schedule created or updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/HostSchedule'
 *       400:
 *         description: Invalid request (missing fields or invalid hours)
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       403:
 *         description: Forbidden - only creator can schedule
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Host not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *
 * /api/v1/hosts/{hostId}/schedule/{scheduleId}:
 *   delete:
 *     summary: Remove host from broadcast schedule
 *     tags:
 *       - Hosts
 *     security:
 *       - BearerAuth: []
 *     description: Remove a host from a specific scheduled broadcast slot. Only the host creator can delete.
 *     parameters:
 *       - in: path
 *         name: hostId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the host
 *       - in: path
 *         name: scheduleId
 *         required: true
 *         schema:
 *           type: string
 *         description: Unique identifier of the schedule slot
 *     responses:
 *       200:
 *         description: Schedule deleted successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *       403:
 *         description: Forbidden - only creator can delete
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Host or schedule not found
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       401:
 *         description: Unauthorized
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       500:
 *         description: Internal server error
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
export const swaggerHostsPaths = {};
