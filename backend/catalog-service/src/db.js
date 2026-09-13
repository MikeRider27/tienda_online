const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || '192.168.100.14',
  port: Number(process.env.DB_PORT || 5432),
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || '123',
  database: process.env.DB_NAME || 'catalog_db',
});

async function ensureSchema() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS products (
      id SERIAL PRIMARY KEY,
      name VARCHAR(150) NOT NULL,
      description TEXT,
      price NUMERIC(10, 2) NOT NULL,
      image_url TEXT,
      stock INTEGER NOT NULL DEFAULT 0,
      created_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );
  `);

  const { rows } = await pool.query('SELECT COUNT(*)::int AS count FROM products');
  if (rows[0].count === 0) {
    await pool.query(`
      INSERT INTO products (name, description, price, image_url, stock) VALUES
      ('Camiseta Básica', 'Camiseta de algodón 100%, disponible en varios colores', 19.99, 'https://picsum.photos/seed/camiseta/400', 50),
      ('Zapatillas Urbanas', 'Zapatillas cómodas para uso diario', 49.90, 'https://picsum.photos/seed/zapatillas/400', 30),
      ('Mochila Viajera', 'Mochila resistente al agua con múltiples compartimentos', 35.50, 'https://picsum.photos/seed/mochila/400', 20),
      ('Reloj Deportivo', 'Reloj resistente al agua con cronómetro', 89.99, 'https://picsum.photos/seed/reloj/400', 15),
      ('Auriculares Bluetooth', 'Auriculares inalámbricos con cancelación de ruido', 59.99, 'https://picsum.photos/seed/auriculares/400', 40),
      ('Taza Térmica', 'Taza que mantiene la temperatura por horas', 14.99, 'https://picsum.photos/seed/taza/400', 60)
    `);
  }
}

module.exports = { pool, ensureSchema };
