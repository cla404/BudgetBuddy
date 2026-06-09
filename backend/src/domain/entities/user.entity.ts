export interface User {
  id: string;
  email: string;
  name: string;
  createdAt: Date;
}

export interface CreateUserInput {
  email: string;
  password: string;
  name: string;
}

export interface AuthResult {
  user: User;
  token: string;
}
