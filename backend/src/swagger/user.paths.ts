/**
 * @swagger
 * /api/v1/user/preferences:
 *   get:
 *     summary: Get current user's listening preferences
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     responses:
 *       200:
 *         description: User preferences
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/UserPreferences'
 *
 *   put:
 *     summary: Update user's listening preferences
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/UserPreferences'
 *     responses:
 *       200:
 *         description: Preferences updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/UserPreferences'
 *
 * /api/v1/user/history:
 *   get:
 *     summary: Get user's listening history
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 50
 *           maximum: 500
 *       - in: query
 *         name: offset
 *         schema:
 *           type: integer
 *           default: 0
 *     responses:
 *       200:
 *         description: User's listening history
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       trackId:
 *                         type: string
 *                       stationId:
 *                         type: string
 *                       playedAt:
 *                         type: string
 *                         format: date-time
 *                 pagination:
 *                   type: object
 *
 *   post:
 *     summary: Log a track play event
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               trackId:
 *                 type: string
 *               stationId:
 *                 type: string
 *               hostId:
 *                 type: string
 *               positionMs:
 *                 type: integer
 *               durationMs:
 *                 type: integer
 *             required:
 *               - trackId
 *               - stationId
 *     responses:
 *       201:
 *         description: Play event logged successfully
 *
 * /api/v1/user/listening-stats:
 *   get:
 *     summary: Get user's listening statistics (last 30 days)
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     responses:
 *       200:
 *         description: Listening statistics
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 period:
 *                   type: string
 *                 stats:
 *                   type: object
 *                   properties:
 *                     totalTracks:
 *                       type: integer
 *                     totalMinutes:
 *                       type: integer
 *                     averageMinutesPerDay:
 *                       type: integer
 *                     stationBreakdown:
 *                       type: object
 *                     hostBreakdown:
 *                       type: object
 *
 * /api/v1/user/profile:
 *   get:
 *     summary: Get user's profile information
 *     tags:
 *       - User
 *     security:
 *       - BearerAuth: []
 *     responses:
 *       200:
 *         description: User profile
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 id:
 *                   type: string
 *                 email:
 *                   type: string
 *                 displayName:
 *                   type: string
 *                 profileImage:
 *                   type: string
 *                 createdAt:
 *                   type: string
 *                   format: date-time
 */
export const userPaths = {};
