import swaggerJsdoc from 'swagger-jsdoc';

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'WannaBeats API Documentation',
      version: '1.0.0',
      description: 'AI-Powered Personal Radio Platform API with Real-time Host Transitions',
      contact: {
        name: 'WannaBeats Team',
        email: 'team@wannabeats.local',
      },
    },
    servers: [
      {
        url: 'http://localhost:3000',
        description: 'Development server',
      },
      {
        url: 'https://api.wannabeats.local',
        description: 'Production server',
      },
    ],
    tags: [
      {
        name: 'Health',
        description: 'Server health check endpoints',
      },
      {
        name: 'Authentication',
        description: 'User authentication and authorization',
      },
      {
        name: 'Stations',
        description: 'Radio station management and playlist generation',
      },
      {
        name: 'Hosts',
        description: 'Host personality configuration and scheduling',
      },
      {
        name: 'User',
        description: 'User preferences, history, and profile',
      },
    ],
  },
  apis: ['./src/swagger/*.paths.ts', './src/swagger/schemas.ts'],
};

export const swaggerSpec = swaggerJsdoc(options);
