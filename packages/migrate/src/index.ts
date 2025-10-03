import dayjs from 'dayjs';
import { connectDatabases, disconnectDatabases, getOldDbConfig } from './common/database.js';
import { migrateUsers } from './migrations/user.js';
import { MigrationType } from './types/index.js';

async function runMigration(migrationType: MigrationType) {
  const oldDbConfig = getOldDbConfig();
  const connections = await connectDatabases(oldDbConfig);

  try {
    switch (migrationType) {
      case 'user':
        await migrateUsers(connections);
        break;

      default:
        throw new Error(`未対応の移行タイプ: ${migrationType}`);
    }
  } finally {
    await disconnectDatabases(connections);
  }
}

async function main() {
  if (!process.env.MIGRATE_TYPE) {
    throw new Error('MIGRATE_TYPE環境変数が設定されていません。');
  }
  const migrationType = process.env.MIGRATE_TYPE as MigrationType;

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
