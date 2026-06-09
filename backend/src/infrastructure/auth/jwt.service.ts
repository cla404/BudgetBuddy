import jwt from 'jsonwebtoken';
import { UnauthorizedError } from '../../domain/errors/domain.error.js';
import type { TokenService } from '../../domain/services/auth.service.js';

export class JwtTokenService implements TokenService {
  private readonly secret: string;

  constructor() {
    const secret = process.env.JWT_SECRET;
    if (!secret) {
      throw new Error('JWT_SECRET is not set');
    }
    this.secret = secret;
  }

  sign(payload: { userId: string; email: string }): string {
    return jwt.sign(payload, this.secret, { expiresIn: '7d' });
  }

  verify(token: string): { userId: string; email: string } {
    try {
      const decoded = jwt.verify(token, this.secret) as { userId: string; email: string };
      return decoded;
    } catch {
      throw new UnauthorizedError('Invalid or expired token');
    }
  }
}
