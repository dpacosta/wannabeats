/**
 * @swagger
 * /api/v1/stations:
 *   get:
 *     summary: List all stations for current user
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 50
 *           maximum: 100
 *       - in: query
 *         name: offset
 *         schema:
 *           type: integer
 *           default: 0
 *     responses:
 *       200:
 *         description: List of user's stations
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Station'
 *                 pagination:
 *                   type: object
 *                   properties:
 *                     total:
 *                       type: integer
 *                     limit:
 *                       type: integer
 *                     offset:
 *                       type: integer
 *
 *   post:
 *     summary: Create new station
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *               description:
 *                 type: string
 *               genre:
 *                 type: string
 *               vibe:
 *                 type: string
 *               mood:
 *                 type: string
 *               hostIds:
 *                 type: array
 *                 items:
 *                   type: string
 *             required:
 *               - name
 *     responses:
 *       201:
 *         description: Station created successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Station'
 *
 * /api/v1/stations/{stationId}:
 *   get:
 *     summary: Get station details
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Station details
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Station'
 *       404:
 *         description: Station not found
 *
 *   put:
 *     summary: Update station (owner only)
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *               description:
 *                 type: string
 *               genre:
 *                 type: string
 *               vibe:
 *                 type: string
 *               mood:
 *                 type: string
 *     responses:
 *       200:
 *         description: Station updated successfully
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Station'
 *
 *   delete:
 *     summary: Delete station (owner only)
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Station deleted successfully
 *
 * /api/v1/stations/{stationId}/playlist:
 *   post:
 *     summary: Generate playlist for station (calls RecommendationEngine)
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 50
 *           maximum: 200
 *     responses:
 *       200:
 *         description: Generated playlist
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/PlaylistResponse'
 *
 * /api/v1/stations/{stationId}/follow:
 *   post:
 *     summary: Follow a station
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Station followed successfully
 *
 *   delete:
 *     summary: Unfollow a station
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     parameters:
 *       - in: path
 *         name: stationId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Station unfollowed successfully
 *
 * /api/v1/stations/generate-starters:
 *   post:
 *     summary: Generate personalized starter stations for first-time users
 *     tags:
 *       - Stations
 *     security:
 *       - BearerAuth: []
 *     requestBody:
 *       required: false
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               count:
 *                 type: integer
 *                 minimum: 1
 *                 maximum: 5
 *                 default: 3
 *               idempotencyKey:
 *                 type: string
 *                 minLength: 8
 *                 maxLength: 128
 *               moodInfluence:
 *                 type: string
 *                 enum:
 *                   - calm
 *                   - energetic
 *                   - balanced
 *     responses:
 *       201:
 *         description: Starter stations created
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 data:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Station'
 *                 source:
 *                   type: string
 *                   enum:
 *                     - created
 *                     - existing
 *                     - idempotent
 *                 createdCount:
 *                   type: integer
 *       200:
 *         description: Existing or idempotent starter stations returned
 */
export const stationsPaths = {};
