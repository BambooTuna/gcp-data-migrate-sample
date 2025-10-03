import mysql from 'mysql2/promise';
import { PrismaClient } from '@prisma/client';
import dayjs from 'dayjs';

interface OldUser {
  id: string;
  email: string;
  name?: string;
  created_at: Date;
  updated_at: Date;
  deleted_at?: Date;
}

class UserMigration {
  private oldDb: mysql.Connection;
  private newDb: PrismaClient;

  constructor(oldDbConfig: mysql.ConnectionOptions) {
    this.oldDb = mysql.createConnection(oldDbConfig);
    this.newDb = new PrismaClient();
  }

  async connect() {
    await this.oldDb.connect();
    await this.newDb.$connect();
    console.log('データベース接続完了');
  }

  async disconnect() {
    await this.oldDb.end();
    await this.newDb.$disconnect();
    console.log('データベース接続切断');
  }

  async migrateUsers() {
    console.log('Userテーブルの移行を開始');

    const [rows] = await this.oldDb.execute<mysql.RowDataPacket[]>(
      'SELECT id, email, name, created_at, updated_at, deleted_at FROM users ORDER BY created_at'
    );

    console.log(`移行対象: ${rows.length}件のユーザー`);

    let successCount = 0;
    let errorCount = 0;

    for (const row of rows) {
      try {
        const oldUser = row as unknown as OldUser;

        await this.newDb.user.upsert({
          where: { id: oldUser.id },
          create: {
            id: oldUser.id,
            email: oldUser.email,
            name: oldUser.name || null,
            createdAt: dayjs(oldUser.created_at).toDate(),
            updatedAt: dayjs(oldUser.updated_at).toDate(),
            deletedAt: oldUser.deleted_at ? dayjs(oldUser.deleted_at).toDate() : null,
          },
          update: {
            email: oldUser.email,
            name: oldUser.name || null,
            updatedAt: dayjs(oldUser.updated_at).toDate(),
            deletedAt: oldUser.deleted_at ? dayjs(oldUser.deleted_at).toDate() : null,
          },
        });

        successCount++;
        if (successCount % 100 === 0) {
          console.log(`進捗: ${successCount}/${rows.length}件完了`);
        }
      } catch (error) {
        console.error(`ユーザー ${(row as any).id} の移行でエラー:`, error);
        errorCount++;
      }
    }

    console.log(`Userテーブル移行完了: 成功 ${successCount}件, エラー ${errorCount}件`);
  }
}

async function runMigration(migrationType: string) {
  const oldDbConfig = {
    host: process.env.OLD_DB_HOST || 'localhost',
    port: parseInt(process.env.OLD_DB_PORT || '3306'),
    user: process.env.OLD_DB_USER || 'root',
    password: process.env.OLD_DB_PASSWORD || '',
    database: process.env.OLD_DB_NAME || 'old_database',
  };

  switch (migrationType) {
    case 'user':
      const userMigration = new UserMigration(oldDbConfig);
      try {
        await userMigration.connect();
        await userMigration.migrateUsers();
      } finally {
        await userMigration.disconnect();
      }
      break;

    default:
      throw new Error(`未対応の移行タイプ: ${migrationType}`);
  }
}

async function main() {
  const migrationType = process.env.MIGRATE_TYPE || 'user';

  console.log(`データ移行開始: ${migrationType}`);
  console.log(`実行時刻: ${dayjs().format('YYYY-MM-DD HH:mm:ss')}`);

  try {
    await runMigration(migrationType);
    console.log('データ移行完了');
  } catch (error) {
    console.error('データ移行エラー:', error);
    throw error;
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
