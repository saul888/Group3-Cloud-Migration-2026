'use strict';
const express = require('express');
const expressLayouts = require('express-ejs-layouts');
const bodyParser = require('body-parser');
const path = require('path');
require('dotenv').config();

const { initDatabase, databaseReady, closeDatabase } = require('./config/database');
const Product = require('./models/product');
const Order = require('./models/order');
const app = express();
const PORT = process.env.PORT || 3000;

app.use(bodyParser.json({ limit: '100kb' }));
app.use(bodyParser.urlencoded({ extended: true }));
app.use(express.static('public'));
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(expressLayouts);
app.set('layout', 'layout');

// Liveness is separate from readiness for correct Kubernetes probes.
app.get('/health', (req, res) => res.status(200).json({ status: 'ok' }));
app.get('/ready', async (req, res) => {
  const ready = await databaseReady();
  res.status(ready ? 200 : 503).json({ status: ready ? 'ready' : 'not-ready' });
});

app.get('/', async (req, res) => {
  try { res.render('index', { products: await Product.getAll() }); }
  catch (error) { console.error('Error fetching products:', error); res.status(500).render('error', { message: 'Failed to load products' }); }
});
app.get('/admin', async (req, res) => {
  try { res.render('admin', { products: await Product.getAll(), orders: await Order.getAll() }); }
  catch (error) { console.error('Error loading admin:', error); res.status(500).render('error', { message: 'Failed to load admin data' }); }
});
app.get('/cart', (req, res) => res.render('cart'));

app.get('/api/products', async (req, res) => {
  try { res.json(await Product.getAll()); }
  catch (error) { console.error('Error fetching products:', error); res.status(500).json({ error: 'Failed to fetch products' }); }
});
app.post('/api/products', async (req, res) => {
  try {
    const { name, price, description, stock } = req.body;
    if (!name || price === undefined || !description || stock === undefined) {
      return res.status(400).json({ error: 'All fields are required' });
    }
    res.status(201).json(await Product.create({ name, price, description, stock }));
  } catch (error) {
    console.error('Error creating product:', error);
    res.status(error.status || 400).json({ error: error.message || 'Failed to create product' });
  }
});
app.delete('/api/products/:id', async (req, res) => {
  try {
    const deleted = await Product.delete(req.params.id);
    if (!deleted) return res.status(404).json({ error: 'Product not found' });
    res.json({ message: 'Product deleted successfully' });
  } catch (error) { console.error('Error deleting product:', error); res.status(500).json({ error: 'Failed to delete product' }); }
});
app.post('/api/orders', async (req, res) => {
  try {
    const { items, customerInfo } = req.body;
    if (!Array.isArray(items) || !items.length || !customerInfo) {
      return res.status(400).json({ error: 'Items and customer info are required' });
    }
    res.status(201).json(await Order.create({ items, customerInfo }));
  } catch (error) {
    console.error('Error creating order:', error);
    res.status(error.status || 500).json({ error: error.status ? error.message : 'Failed to create order' });
  }
});
app.get('/api/orders', async (req, res) => {
  try { res.json(await Order.getAll()); }
  catch (error) { console.error('Error fetching orders:', error); res.status(500).json({ error: 'Failed to fetch orders' }); }
});
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).render('error', { message: 'Something went wrong!' });
});
app.use((req, res) => res.status(404).render('error', { message: 'Page not found' }));

async function main() {
  await initDatabase();
  const server = app.listen(PORT, () => console.log(`Flash Tans (MongoDB) on port ${PORT}`));
  const shutdown = () => server.close(() => closeDatabase().finally(() => process.exit(0)));
  process.on('SIGTERM', shutdown);
  process.on('SIGINT', shutdown);
}
main().catch(error => {
  console.error('Unable to start Flash Tans:', error.message);
  process.exit(1);
});
