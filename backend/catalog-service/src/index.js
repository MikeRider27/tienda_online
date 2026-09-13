require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { pool, ensureSchema } = require('./db');
const { requireAuth } = require('./auth-middleware');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3002;

app.get('/health', (_req, res) => res.json({ status: 'ok', service: 'catalog-service' }));

app.get('/products', async (_req, res) => {
  try {
    const result = await pool.query('SELECT * FROM products ORDER BY id ASC');
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

app.get('/products/:id', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM products WHERE id = $1', [req.params.id]);
    if (result.rows.length === 0) return res.status(404).json({ error: 'producto no encontrado' });
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

// Crear producto requiere estar autenticado (por simplicidad, cualquier usuario logueado puede administrar el catálogo)
app.post('/products', requireAuth, async (req, res) => {
  try {
    const { name, description, price, image_url, stock } = req.body || {};
    if (!name || price === undefined) {
      return res.status(400).json({ error: 'name y price son requeridos' });
    }

    const result = await pool.query(
      'INSERT INTO products (name, description, price, image_url, stock) VALUES ($1, $2, $3, $4, $5) RETURNING *',
      [name, description || null, price, image_url || null, stock || 0]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

app.put('/products/:id', requireAuth, async (req, res) => {
  try {
    const { name, description, price, image_url, stock } = req.body || {};
    const result = await pool.query(
      `UPDATE products SET
        name = COALESCE($1, name),
        description = COALESCE($2, description),
        price = COALESCE($3, price),
        image_url = COALESCE($4, image_url),
        stock = COALESCE($5, stock)
       WHERE id = $6 RETURNING *`,
      [name, description, price, image_url, stock, req.params.id]
    );
    if (result.rows.length === 0) return res.status(404).json({ error: 'producto no encontrado' });
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

app.delete('/products/:id', requireAuth, async (req, res) => {
  try {
    const result = await pool.query('DELETE FROM products WHERE id = $1 RETURNING id', [req.params.id]);
    if (result.rows.length === 0) return res.status(404).json({ error: 'producto no encontrado' });
    res.status(204).send();
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'error interno del servidor' });
  }
});

ensureSchema()
  .then(() => {
    app.listen(PORT, () => console.log(`catalog-service escuchando en el puerto ${PORT}`));
  })
  .catch((err) => {
    console.error('No se pudo inicializar el esquema de catalog-service:', err);
    process.exit(1);
  });
