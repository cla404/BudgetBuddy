import { eq } from 'drizzle-orm';
import type { User } from '../../../domain/entities/user.entity.js';
import type { UserRepository } from '../../../domain/repositories/user.repository.js';
import { db } from '../connection.js';
import { users } from '../schema.js';

function mapUser(row: typeof users.$inferSelect): User {
  return {
    id: row.id,
    email: row.email,
    name: row.name,
    createdAt: row.createdAt,
  };
}

export class DrizzleUserRepository implements UserRepository {
  async findByEmail(email: string): Promise<(User & { passwordHash: string }) | null> {
    const [row] = await db.select().from(users).where(eq(users.email, email)).limit(1);
    if (!row) return null;
    return { ...mapUser(row), passwordHash: row.passwordHash };
  }

  async findById(id: string): Promise<User | null> {
    const [row] = await db.select().from(users).where(eq(users.id, id)).limit(1);
    return row ? mapUser(row) : null;
  }

  async create(input: {
    email: string;
    name: string;
    passwordHash: string;
  }): Promise<User> {
    const [row] = await db
      .insert(users)
      .values({
        email: input.email,
        name: input.name,
        passwordHash: input.passwordHash,
      })
      .returning();
    return mapUser(row);
  }
}
