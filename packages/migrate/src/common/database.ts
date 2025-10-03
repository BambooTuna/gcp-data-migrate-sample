import mysql from 'mysql2/promise';
import { PrismaClient } from '@prisma/client';

export interface DatabaseConnections {
  oldDb: mysql.Connection;
  newDb: PrismaClient;
}

export interface DatabaseConfig {
  host: string;
  port: number;
  user: string;
  password: string;
  database: string;
}

export async function connectDatabases(oldDbConfig: DatabaseConfig): Promise<DatabaseConnections> {
  const oldDb = await mysql.createConnection(oldDbConfig);
  const newDb = new PrismaClient();

  await newDb.$connect();

  console.log('データベース接続完了');

  return { oldDb, newDb };
}

export async function disconnectDatabases(connections: DatabaseConnections): Promise<void> {
  await connections.oldDb.end();
  await connections.newDb.$disconnect();

  console.log('データベース接続切断');
}

function parseOldDatabaseUrl(url: string): DatabaseConfig {
  try {
    const parsedUrl = new URL(url);

    if (parsedUrl.protocol !== 'mysql:') {
      throw new Error('接続文字列のプロトコルはmysql:である必要があります');
    }

    const host = parsedUrl.hostname;
    const port = parsedUrl.port ? parseInt(parsedUrl.port) : 3306;
    const user = parsedUrl.username;
    const password = parsedUrl.password;
    const database = parsedUrl.pathname.slice(1);

    if (!host || !user || !database) {
      throw new Error('接続文字列に必要な情報が不足しています');
    }

    return {
      host,
      port,
      user,
      password,
      database,
    };
  } catch (error) {
    throw new Error(`接続文字列の解析に失敗しました: ${error instanceof Error ? error.message : 'Unknown error'}`);
  }
}

export function getOldDbConfig(): DatabaseConfig {
  const oldDatabaseUrl = process.env.OLD_DATABASE_URL;

  if (oldDatabaseUrl) {
    return parseOldDatabaseUrl(oldDatabaseUrl);
  }

  return {
    host: process.env.OLD_DB_HOST || 'localhost',
    port: parseInt(process.env.OLD_DB_PORT || '3306'),
    user: process.env.OLD_DB_USER || 'root',
    password: process.env.OLD_DB_PASSWORD || '',
    database: process.env.OLD_DB_NAME || 'old_database',
  };
}