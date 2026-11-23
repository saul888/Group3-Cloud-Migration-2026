'use strict';
const { v4: uuidv4 } = require('uuid');
const { getDb, getClient } = require('../config/database');
const Product = require('./product');
const Customer = require('./customer');

function problem(message, status = 400) {
  const error = new Error(message);
  error.status = status;
  return error;
}

class Order {
  static collection() { return getDb().collection('orders'); }

  // A replica set is required: MongoDB transactions keep order, customer, and
  // stock updates atomic, including under concurrent purchases.
  static async create({ customerInfo, items }) {
    if (!customerInfo || !Array.isArray(items) || !items.length) {
      throw problem('Items and customer info are required');
    }
    const session = getClient().startSession();
    let orderId;
    try {
      await session.withTransaction(async () => {
        // Local variables are recreated when the driver retries a transaction.
        let totalCents = 0;
        const orderItems = [];
        const id = uuidv4();
        const customerId = await Customer.create(customerInfo, { session });
        for (const item of items) {
          const quantity = Number(item.quantity);
          if (!Number.isSafeInteger(quantity) || quantity < 1) {
            throw problem('Order quantity must be a positive integer');
          }
          const productId = String(item.productId);
          const product = await Product.collection().findOne({ id: productId }, { session });
          if (!product) throw problem(`Product ${productId} not found`, 404);
          const result = await Product.collection().updateOne(
            { id: productId, stock: { $gte: quantity } },
            { $inc: { stock: -quantity }, $set: { updated_at: new Date() } },
            { session }
          );
          if (result.modifiedCount !== 1) throw problem(`Insufficient stock for ${product.name}`);
          const priceCents = Math.round(Number(product.price) * 100);
          const subtotalCents = priceCents * quantity;
          totalCents += subtotalCents;
          orderItems.push({
            id: uuidv4(), order_id: id,
            product_id: product.id, product_name: product.name,
            price: priceCents / 100, quantity, subtotal: subtotalCents / 100
          });
        }
        const order = {
          _id: id, id, customer_id: customerId,
          total: Math.round(totalCents) / 100,
          status: 'pending', created_at: new Date(), items: orderItems
        };
        await this.collection().insertOne(order, { session });
        orderId = id;
      });
      return await this.getById(orderId);
    } finally {
      await session.endSession();
    }
  }

  static async getById(id) {
    const order = await this.collection().findOne({ id: String(id) });
    if (!order) return null;
    const customer = await Customer.getById(order.customer_id);
    return {
      ...order,
      customer_name: customer?.name || null,
      customer_email: customer?.email || null,
      customer_address: customer?.address || null,
      items: order.items || []
    };
  }

  static async getAll() {
    return this.collection().aggregate([
      { $lookup: { from: 'customers', localField: 'customer_id', foreignField: 'id', as: '_customer' } },
      { $addFields: {
        customer_name: { $arrayElemAt: ['$_customer.name', 0] },
        customer_email: { $arrayElemAt: ['$_customer.email', 0] }
      } },
      { $project: { _customer: 0 } },
      { $sort: { created_at: -1 } }
    ]).toArray();
  }
}

module.exports = Order;
