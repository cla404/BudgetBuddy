export interface Category {
  id: string;
  userId: string | null;
  name: string;
  icon: string;
  color: string;
}

export interface CreateCategoryInput {
  userId: string;
  name: string;
  icon?: string;
  color?: string;
}
