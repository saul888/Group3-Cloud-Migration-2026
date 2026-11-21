'use strict';
// Read-only extraction from legacy MySQL, explicit --write for MongoDB.
// Do not run --write until the three team items and a MySQL backup are verified.
require('dotenv').config();
const mysql = require('mysql2/promise');
const { MongoClient } = require('mongodb');
const fs = require('fs');

const WRITE = process.argv.includes('--write');
const ALLOW_EXISTING = process.argv.includes('--allow-existing');
const MONGO_DB_NAME = process.env.MONGO_DB_NAME || 'flash_tans_db';
const srcTables = ['products', 'customers', 'orders', 'order_items'];
const targetCollections = ['products', 'customers', 'orders'];

function money(x) {
  const n = Number(x);
  if (!Number.isFinite(n)) throw new Error(`Invalid currency value ${x}`);
  return Math.round(n * 100) / 100;
}
function dateOrNull(x) { return x ? new Date(x) : null; }
function convert(mysqlRows) {
  const products = mysqlRows.products.map(p => ({
    _id: String(p.id), id: String(p.id), name: p.name,
    price: money(p.price), description: p.description || '',
    image: p.image || '/images/placeholder.jpg',
    stock: Number(p.stock || 0),
    created_at: dateOrNull(p.created_at), updated_at: dateOrNull(p.updated_at)
  }));
  const customers = mysqlRows.customers.map(c => ({
    _id: String(c.id), id: String(c.id), name: c.name,
    email: c.email, address: c.address,
    created_at: dateOrNull(c.created_at)
  }));
  const itemsByOrder = new Map();
  for (const item of mysqlRows.order_items) {
    const key = String(item.order_id);
    const list = itemsByOrder.get(key) || [];
    list.push({
      id: String(item.id), order_id: key,
      product_id: String(item.product_id), product_name: item.product_name,
      price: money(item.price), quantity: Number(item.quantity),
      subtotal: money(item.subtotal)
    });
    itemsByOrder.set(key, list);
  }
  const orders = mysqlRows.orders.map(o => ({
    _id: String(o.id), id: String(o.id), customer_id: o.customer_id ? String(o.customer_id) : null,
    total: money(o.total), status: o.status || 'pending',
    created_at: dateOrNull(o.created_at), items: itemsByOrder.get(String(o.id)) || []
  }));
  return { products, customers, orders };
}

async function main() {
  if (!process.env.MYSQL_PASSWORD) throw new Error('Set MYSQL_PASSWORD in your private environment');
  if (!process.env.MONGO_URI && WRITE) throw new Error('Set MONGO_URI before --write');

  const pool = mysql.createPool({
    host: process.env.MYSQL_HOST || '127.0.0.1',
    port: Number(process.env.MYSQL_PORT || 3306),
    user: process.env.MYSQL_USER || 'root',
    password: process.env.MYSQL_PASSWORD,
    database: process.env.MYSQL_DATABASE || 'flash_tans_db',
    connectionLimit: 2
  });

  let client;
  try {
    // Repeatable-read snapshot avoids inconsistent cross-table counts while exporting.
    const connection = await pool.getConnection();
    let source;
    try {
      await connection.query('SET TRANSACTION ISOLATION LEVEL REPEATABLE READ');
      await connection.query('START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY');
      source = {};
      for (const table of srcTables) {
        const [rows] = await connection.query(`SELECT * FROM \`${table}\``);
        source[table] = rows;
      }
      await connection.commit();
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }

    const docs = convert(source);
    const teamProducts = docs.products.filter(p => p.name.includes('Team 3'));
    if (teamProducts.length !== 3) {
      throw new Error(`Expected exactly 3 Team 3 products, got ${teamProducts.length}; migration aborted`);
    }
    const distinct = new Set(teamProducts.map(p => p.name));
    if (distinct.size !== 3) throw new Error('Duplicate Team 3 product names; migration aborted');
    const sourceCounts = Object.fromEntries(srcTables.map(t => [t, source[t].length]));
    const planned = Object.fromEntries(targetCollections.map(c => [c, docs[c].length]));
    const embedded = docs.orders.reduce((sum, o) => sum + o.items.length, 0);
    if (embedded !== sourceCounts.order_items) throw new Error('Embedded order_item count mismatch');

    console.log('SOURCE ROW COUNTS:', JSON.stringify(sourceCounts));
    console.log('PLANNED MONGO DOCUMENTS:', JSON.stringify(planned));
    console.log('EMBEDDED order_items:', embedded);
    console.log('TEAM 3 PRODUCTS:', JSON.stringify(teamProducts.map(p => ({ id: p.id, name: p.name, price: p.price, stock: p.stock }))));
    if (!WRITE) {
      console.log('DRY RUN ONLY: No MongoDB writes. To migrate later, use --write.');
      return;
    }

    client = new MongoClient(process.env.MONGO_URI, { serverSelectionTimeoutMS: 10000 });
    await client.connect();
    const database = client.db(MONGO_DB_NAME);
    await database.command({ ping: 1 });

    const before = {};
    for (const collection of targetCollections) {
      before[collection] = await database.collection(collection).countDocuments({});
    }
    if (Object.values(before).some(n => n !== 0) && !ALLOW_EXISTING) {
      throw new Error('Destination collections are not empty. Migration halted before any writes. ' +
        'Inspect destination data before deciding whether --allow-existing is appropriate.');
    }

    for (const collection of targetCollections) {
      const rows = docs[collection];
      for (let offset = 0; offset < rows.length; offset += 100) {
        const batch = rows.slice(offset, offset + 100);
        await database.collection(collection).bulkWrite(batch.map(doc => ({
          replaceOne: { filter: { _id: doc._id }, replacement: doc, upsert: true }
        })), { ordered: true });
      }
    }
    const actual = {};
    for (const collection of targetCollections) {
      actual[collection] = await database.collection(collection).countDocuments({});
      if (!ALLOW_EXISTING && actual[collection] !== planned[collection]) {
        throw new Error(`${collection} count mismatch: ${actual[collection]} != ${planned[collection]}`);
      }
      // Check every migrated ID, not just collection totals.
      for (let offset = 0; offset < docs[collection].length; offset += 100) {
        const ids = docs[collection].slice(offset, offset + 100).map(x => x._id);
        const found = await database.collection(collection).countDocuments({ _id: { $in: ids } });
        if (found !== ids.length) throw new Error(`${collection}: missing migrated document IDs`);
      }
    }
    for (const item of teamProducts) {
      const actualProduct = await database.collection('products').findOne({ _id: item._id });
      if (!actualProduct || actualProduct.name !== item.name || actualProduct.price !== item.price || actualProduct.stock !== item.stock || actualProduct.description !== item.description) {
        throw new Error(`Team 3 data mismatch for ${item.name}`);
      }
    }
    const embeddedActual = (await database.collection('orders').aggregate([
      { $match: { _id: { $in: docs.orders.map(o => o._id) } } },
      { $project: { count: { $size: { $ifNull: ['$items', []] } } } },
      { $group: { _id: null, total: { $sum: '$count' } } }
    ]).toArray())[0]?.total || 0;
    if (embeddedActual !== embedded) throw new Error('Embedded order items failed verification');

    const summary = {
      timestamp: new Date().toISOString(),
      mysql_rows_read: sourceCounts,
      mongodb_documents_written_or_updated: planned,
      mongodb_total_documents: actual,
      order_items_embedded_in_orders: embedded,
      team3_products_verified: teamProducts.length,
      matching_migrated_ids: true,
      destination_preexisting_counts: before
    };
    console.log('RECONCILIATION SUCCESS:', JSON.stringify(summary, null, 2));
    // Optional local evidence file; no secrets are included.
    if (process.env.MIGRATION_REPORT_PATH) {
      fs.writeFileSync(process.env.MIGRATION_REPORT_PATH, JSON.stringify(summary, null, 2) + '\n', { flag: 'w', mode: 0o600 });
    }
  } finally {
    if (client) await client.close();
    await pool.end();
  }
}

if (require.main === module) main().catch(err => { console.error('MIGRATION FAILED:', err.message); process.exitCode = 1; });
module.exports = { convert };
