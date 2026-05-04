import { describe, it, expect, vi } from 'vitest';
import express from 'express';
import { z } from 'zod';
import { validateBody } from '../../../src/api/middleware/validation';

describe('validateBody middleware', () => {
  it('calls next and replaces req.body when schema is valid', () => {
    const schema = z.object({ name: z.string() });
    const req = { body: { name: 'Alice' } } as unknown as express.Request;
    const res = {} as express.Response;
    const next = () => {};

    const mw = validateBody(schema);
    mw(req, res, next);

    expect(req.body).toEqual({ name: 'Alice' });
  });

  it('responds 400 on invalid body', () => {
    const schema = z.object({ age: z.number() });
    const req = { body: { age: 'not-a-number' } } as unknown as express.Request;

    const json = vi.fn();
    const status = vi.fn(() => ({ json }));
    const res = { status } as unknown as express.Response;

    const next = () => {
      // should not be called
      throw new Error('next should not be called');
    };

    const mw = validateBody(schema);
    mw(req, res, next);

    expect(status).toHaveBeenCalledWith(400);
    expect(json).toHaveBeenCalled();
  });
});
