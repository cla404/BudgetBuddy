export interface PasswordService {
  hash(password: string): Promise<string>;
  compare(password: string, hash: string): Promise<boolean>;
}

export interface TokenService {
  sign(payload: { userId: string; email: string }): string;
  verify(token: string): { userId: string; email: string };
}
