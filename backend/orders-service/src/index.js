require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { pool, ensureSchema } = require('./db');
const { requireAuth } = require('./auth-middleware');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3003;

app.get('/health', (_req, res) => res.json({ status: 'ok', service: 'orders-service' }));

app.post('/orders', requireAuth, async (req, res) => {
  const client = await pool.connect();
  try {
    const { items } = req.body || {};
    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({ error: 'items es requerido y no puede estar vacío' });
    }

    const total = items.reduce((sum, item) => sum + Number(item.unit_price) * Number(item.quantity), 0);

    await client.query('BEGIN');
    const orderResult = await client.query(
      'INSERT INTO orders (user_id, total) VALUES ($1, $2) RETURNING *',
      [req.user.sub, total]
    );
    const order = orderResult.rows[0];

    for (const item of items) {
      await client.query(
        'INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity) VALUES ($1, $2, $3, $4, $5)',
        [order.id, item.product_id, item.product_name, item.unit_price, item.quantity]
      );
    }

    await client.query('COMMIT');
    res.status(201).json({ ...order, items });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  } finally {
    client.release();
  }
});

app.get('/orders', requireAuth, async (req, res) => {
  try {
    const ordersResult = await pool.query(
      'SELECT * FROM orders WHERE user_id = $1 ORDER BY created_at DESC',
      [req.user.sub]
    );
    const orders = ordersResult.rows;

    for (const order of orders) {
      const itemsResult = await pool.query('SELECT * FROM order_items WHERE order_id = $1', [order.id]);
      order.items = itemsResult.rows;
    }

    res.json(orders);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

app.get('/orders/:id', requireAuth, async (req, res) => {
  try {
    const orderResult = await pool.query(
      'SELECT * FROM orders WHERE id = $1 AND user_id = $2',
      [req.params.id, req.user.sub]
    );
    if (orderResult.rows.length === 0) return res.status(404).json({ error: 'pedido no encontrado' });

    const order = orderResult.rows[0];
    const itemsResult = await pool.query('SELECT * FROM order_items WHERE order_id = $1', [order.id]);
    order.items = itemsResult.rows;

    res.json(order);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

ensureSchema()
  .then(() => {
    app.listen(PORT, () => console.log(`orders-service escuchando en el puerto ${PORT}`));
  })
  .catch((err) => {
    console.error('No se pudo inicializar el esquema de orders-service:', err);
    process.exit(1);
  });
