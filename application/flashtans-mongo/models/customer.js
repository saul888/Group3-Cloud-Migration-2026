'use strict';
const { v4: uuidv4 } = require('uuid');
const { getDb } = require('../config/database');

class Customer {
  static collection() { return getDb().collection('customers'); }
  static async create(customerData, options = {}) {
    const name = String(customerData.name || '').trim();
    const email = String(customerData.email || '').trim();
    const address = String(customerData.address || '');
    if (!name || !email) throw new Error('Customer name and email are required');
    const id = uuidv4();
    await this.collection().insertOne({ _id: id, id, name, email, address, created_at: new Date() }, options);
    return id;
  }
  static async getById(id) {
    return this.collection().findOne({ id: String(id) });
  }
}

module.exports = Customer;
