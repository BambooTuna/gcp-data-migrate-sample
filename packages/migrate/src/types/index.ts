export interface OldUser {
  id: string;
  email: string;
  name?: string;
  created_at: Date;
  updated_at: Date;
  deleted_at?: Date;
}

export interface MigrationProgress {
  successCount: number;
  errorCount: number;
  totalCount?: number;
}

export interface MigrationOptions {
  batchSize?: number;
  progressInterval?: number;
}

export type MigrationType = 'user' | string;