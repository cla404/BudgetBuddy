import type { NextFunction, Request, Response } from 'express';
import type { TokenService } from '../../domain/services/auth.service.js';

export interface AuthenticatedRequest extends Request {
  userId?: string;
}

export function createAuthMiddleware(tokenService: TokenService) {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction): void => {
    const header = req.headers.authorization;
    if (!header?.startsWith('Bearer ')) {
      res.status(401).json({ error: 'Missing authorization token' });
      return;
    }

    try {
      const token = header.slice(7);
      const payload = tokenService.verify(token);
      req.userId = payload.userId;
      next();
    } catch {
      res.status(401).json({ error: 'Invalid or expired token' });
    }
  };
}
