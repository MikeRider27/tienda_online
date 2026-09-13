#!/bin/sh
set -e

export PGPASSWORD="$DB_PASSWORD"

echo "Esperando a que Postgres ($DB_HOST:$DB_PORT) esté disponible..."
until pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" >/dev/null 2>&1; do
  echo "  Postgres aún no responde, reintentando en 2s..."
  sleep 2
done

echo "Creando bases de datos (si no existen)..."
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d postgres -v ON_ERROR_STOP=1 -f /sql/00-create-databases.sql

echo "Bases de datos listas. Las tablas las crea cada microservicio al arrancar."
echo "db-init completado."
