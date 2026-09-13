-- Crea las bases de datos de cada microservicio si no existen (ejecutar conectado a la BD "postgres")
SELECT 'CREATE DATABASE auth_db'    WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'auth_db')\gexec
SELECT 'CREATE DATABASE catalog_db' WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'catalog_db')\gexec
SELECT 'CREATE DATABASE orders_db'  WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'orders_db')\gexec
