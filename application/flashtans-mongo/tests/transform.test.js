'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { convert } = require('../migration/mysql-to-mongo');

test('preserves legacy IDs and embeds MySQL order_items within MongoDB orders', () => {
  const mysql = {
    products: [{ id: 'p1', name: 'Team 3 Mug', price: '15.00', description: 'Test', stock: 40, created_at: new Date('2026-11-20Z'), updated_at: null }],
    customers: [{ id: 'c1', name: 'Example', email: 'example@test.invalid', address: 'A', created_at: null }],
    orders: [{ id: 'o1', customer_id: 'c1', total: '30.00', status: 'pending', created_at: null }],
    order_items: [{ id: 'i1', order_id: 'o1', product_id: 'p1', product_name: 'Team 3 Mug', price: '15.00', quantity: 2, subtotal: '30.00' }]
  };
  const out = convert(mysql);
  assert.equal(out.products[0]._id, 'p1');
  assert.equal(out.products[0].id, 'p1');
  assert.equal(out.products[0].price, 15);
  assert.equal(out.products[0].stock, 40);
  assert.equal(out.customers[0].id, 'c1');
  assert.equal(out.orders[0].customer_id, 'c1');
  assert.equal(out.orders[0].items[0].product_id, 'p1');
  assert.equal(out.orders[0].items[0].quantity, 2);
  assert.equal(out.orders[0].items[0].subtotal, 30);
});
