'use strict';
const { v4: uuidv4 } = require('uuid');
const { getDb } = require('../config/database');

function validPrice(value) {
  const n = Number(value);
  if (!Number.isFinite(n) || n <= 0) throw new Error('Price must be positive');
  return Math.round(n * 100) / 100;
}
function validStock(value) {
  const n = Number(value);
  if (!Number.isSafeInteger(n) || n < 0) throw new Error('Stock must be a nonnegative integer');
  return n;
}

class Product {
  static collection() { return getDb().collection('products'); }
  static async getAll() {
    return this.collection().find({}).sort({ created_at: -1 }).toArray();
  }
  static async getById(id) {
    return this.collection().findOne({ id: String(id) });
  }
  static async create(data) {
    const id = uuidv4();
    const now = new Date();
    const doc = {
      _id: id, id,
      name: String(data.name || '').trim(),
      price: validPrice(data.price),
      description: String(data.description || '').trim(),
      image: data.image || '/images/placeholder.jpg',
      stock: validStock(data.stock),
      created_at: now, updated_at: now
    };
    if (!doc.name) throw new Error('Product name must not be empty');
    await this.collection().insertOne(doc);
    return doc;
  }
  static async update(id, data) {
    const update = {
      name: String(data.name || '').trim(),
      price: validPrice(data.price),
      description: String(data.description || '').trim(),
      stock: validStock(data.stock),
      updated_at: new Date()
    };
    if (!update.name) throw new Error('Product name must not be empty');
    const result = await this.collection().updateOne({ id: String(id) }, { $set: update });
    return result.matchedCount ? this.getById(id) : null;
  }
  static async delete(id) {
    const result = await this.collection().deleteOne({ id: String(id) });
    return result.deletedCount === 1;
  }
  static async updateStock(id, quantity, options = {}) {
    const n = Number(quantity);
    if (!Number.isSafeInteger(n) || n <= 0) throw new Error('Quantity must be a positive integer');
    const result = await this.collection().updateOne(
      { id: String(id), stock: { $gte: n } },
      { $inc: { stock: -n }, $set: { updated_at: new Date() } }, options
    );
    return result.modifiedCount === 1;
  }
}

module.exports = Product;
