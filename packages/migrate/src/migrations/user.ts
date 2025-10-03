import dayjs from 'dayjs';
import { DatabaseConnections } from '../common/database';
import { OldUser, MigrationProgress, MigrationOptions } from '../types/index';

const BATCH_SIZE = 1000;
const PROGRESS_INTERVAL = 100;

export async function migrateUsers(
  connections: DatabaseConnections,
  options: MigrationOptions = {}
): Promise<MigrationProgress> {
  const { batchSize = BATCH_SIZE, progressInterval = PROGRESS_INTERVAL } = options;

  console.log('Userテーブルの移行を開始');

  const progress: MigrationProgress = {
    successCount: 0,
    errorCount: 0,
  };

  let offset = 0;
  let hasMoreData = true;

  while (hasMoreData) {
    try {
      const query = `SELECT id, email, name, created_at, updated_at, deleted_at
                     FROM users
                     ORDER BY created_at
                     LIMIT ? OFFSET ?`;

      const [rows] = await connections.oldDb.execute(query, [batchSize, offset]);
      const users = rows as OldUser[];

      if (users.length === 0) {
        hasMoreData = false;
        break;
      }

      const userBatch = users.map(oldUser => ({
        id: oldUser.id,
        email: oldUser.email,
        name: oldUser.name || null,
        createdAt: dayjs(oldUser.created_at).toDate(),
        updatedAt: dayjs(oldUser.updated_at).toDate(),
        deletedAt: oldUser.deleted_at ? dayjs(oldUser.deleted_at).toDate() : null,
      }));

      try {
        await processBatch(connections, userBatch);
        progress.successCount += userBatch.length;

        if (progress.successCount % progressInterval === 0) {
          console.log(`進捗: ${progress.successCount}件完了`);
        }
      } catch (error) {
        console.error('バッチ処理でエラー:', error);
        progress.errorCount += userBatch.length;
      }

      offset += batchSize;

      if (users.length < batchSize) {
        hasMoreData = false;
      }
    } catch (error) {
      console.error('クエリ実行でエラー:', error);
      progress.errorCount += batchSize;
      hasMoreData = false;
    }
  }

  console.log(`Userテーブル移行完了: 成功 ${progress.successCount}件, エラー ${progress.errorCount}件`);
  return progress;
}

async function processBatch(
  connections: DatabaseConnections,
  batch: Array<{
    id: string;
    email: string;
    name: string | null;
    createdAt: Date;
    updatedAt: Date;
    deletedAt: Date | null;
  }>
): Promise<void> {
  try {
    await connections.newDb.user.createMany({
      data: batch,
      skipDuplicates: true,
    });
  } catch (error) {
    console.error('バルクインサートに失敗、個別処理を実行:', error);

    for (const user of batch) {
      try {
        await connections.newDb.user.upsert({
          where: { id: user.id },
          create: user,
          update: {
            email: user.email,
            name: user.name,
            updatedAt: user.updatedAt,
            deletedAt: user.deletedAt,
          },
        });
      } catch (individualError) {
        console.error(`ユーザー ${user.id} の個別処理でエラー:`, individualError);
        throw individualError;
      }
    }
  }
}
