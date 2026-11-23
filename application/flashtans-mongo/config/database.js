'use strict';
const { MongoClient } = require('mongodb');
require('dotenv').config();

let client;
let database;

async function initDatabase() {
  const uri = process.env.MONGO_URI;
  if (!uri) throw new Error('MONGO_URI must be configured (do not commit credentials).');

  client = new MongoClient(uri, { serverSelectionTimeoutMS: 10000 });
  try {
    await client.connect();
    database = client.db(process.env.MONGO_DB_NAME || 'flash_tans_db');
    await database.command({ ping: 1 });
    await Promise.all([
      database.collection('products').createIndex({ id: 1 }, { unique: true }),
      database.collection('customers').createIndex({ id: 1 }, { unique: true }),
      database.collection('orders').createIndex({ id: 1 }, { unique: true })
    ]);
    console.log('MongoDB connected successfully');
    // Deliberately no sample-data seeding: migration counts must remain verifiable.
    return database;
  } catch (error) {
    await client.close().catch(() => {});
    client = undefined;
    database = undefined;
    throw error;
  }
}

function getDb() {
  if (!database) throw new Error('MongoDB is not initialized');
  return database;
}

function getClient() {
  if (!client) throw new Error('MongoDB client is not initialized');
  return client;
}

async function databaseReady() {
  if (!database) return false;
  try {
    await database.command({ ping: 1 });
    return true;
  } catch (_) {
    return false;
  }
}

async function closeDatabase() {
  if (client) await client.close();
  client = undefined;
  database = undefined;
}

module.exports = { initDatabase, getDb, getClient, databaseReady, closeDatabase };
