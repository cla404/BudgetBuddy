import bcrypt from 'bcrypt';
import type { PasswordService } from '../../domain/services/auth.service.js';

export class BcryptPasswordService implements PasswordService {
  private readonly rounds = 12;

  async hash(password: string): Promise<string> {
    return bcrypt.hash(password, this.rounds);
  }

  async compare(password: string, hash: string): Promise<boolean> {
    return bcrypt.compare(password, hash);
  }
}
