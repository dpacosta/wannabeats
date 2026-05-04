import { ZodType } from 'zod';
import express from 'express';

export const validateBody =
  (schema: ZodType) =>
  (req: express.Request, res: express.Response, next: express.NextFunction) => {
    try {
      const result = schema.safeParse(req.body);
      if (!result.success) {
        return res
          .status(400)
          .json({ error: 'Invalid request body', details: result.error.issues });
      }
      // Replace body with parsed and typed value
      req.body = result.data;
      return next();
    } catch (error) {
      console.error('Validation middleware error:', error);
      return res.status(500).json({ error: 'Internal server error' });
    }
  };
