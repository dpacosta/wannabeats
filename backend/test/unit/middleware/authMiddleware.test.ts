import { describe, it, expect, vi } from 'vitest';
import type { Request, Response } from 'express';
import { authMiddleware } from '../../../src/api/middleware/auth';

describe('authMiddleware', () => {
  it('returns 401 when no authorization header', async () => {
    const req = { headers: {} } as unknown as Request;
    const json = vi.fn();
    const status = vi.fn(() => ({ json }));
    const res = { status } as unknown as Response;
    const next = vi.fn();

    // Call middleware
    // @ts-ignore - middleware may be async
    await authMiddleware(req, res, next as any);

    expect(status).toHaveBeenCalledWith(401);
    expect(next).not.toHaveBeenCalled();
  });
});
