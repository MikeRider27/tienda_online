# Tienda Online

Sistema de tienda con frontend en **Flutter** y backend en **microservicios Node.js/Express**, todo
dockerizado con Docker Compose. La base de datos es un **PostgreSQL externo** ya existente en
`192.168.100.14:5432` (usuario `postgres`, password `123`) — no se dockeriza Postgres, los contenedores
solo se conectan a él.

## Arquitectura

```
                         ┌─────────────────────┐
   Flutter Web (nginx)   │      gateway         │
   puerto host 8091      │  nginx :80 (8090)    │
        │  HTTP           └─────────┬───┬───┬───┘
        └──────────────────►/api/*  │   │   │
                                     │   │   │
                    ┌────────────────┘   │   └────────────────┐
                    ▼                    ▼                    ▼
            auth-service          catalog-service       orders-service
            Node/Express :3001    Node/Express :3002     Node/Express :3003
                    │                    │                    │
                    └──────────┬─────────┴─────────┬──────────┘
                               ▼                    ▼
                     192.168.100.14:5432 (Postgres externo)
                     bases: auth_db, catalog_db, orders_db
```

- **auth-service**: registro/login con JWT, hash de contraseñas con bcrypt.
- **catalog-service**: CRUD de productos (con datos de ejemplo precargados).
- **orders-service**: creación y consulta de pedidos del usuario autenticado.
- **gateway**: nginx que expone una única API en `/api/...` y enruta a cada microservicio.
- **db-init**: contenedor que se ejecuta una sola vez al iniciar, crea las bases de datos
  `auth_db`, `catalog_db`, `orders_db` en el Postgres externo si no existen. Cada servicio crea
  sus propias tablas automáticamente al arrancar (`CREATE TABLE IF NOT EXISTS`).
- **frontend**: app Flutter compilada a Web y servida con nginx.

Cada microservicio tiene su propia base de datos (patrón *database per service*), típico en
arquitecturas de microservicios.

## Requisitos

- Docker y Docker Compose.
- Acceso de red desde donde corran los contenedores hasta `192.168.100.14:5432`.

## Configuración

Las credenciales de la base de datos y el secreto JWT están en el archivo [.env](.env) en la raíz
del proyecto:

```
DB_HOST=192.168.100.14
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=123
JWT_SECRET=cambia-este-secreto-en-produccion
```

**Cambia `JWT_SECRET` antes de usar esto en producción.**

## Levantar todo con Docker

Desde la raíz del proyecto:

```bash
docker compose up --build
```

Esto hará, en orden:
1. `db-init` crea las bases de datos `auth_db`, `catalog_db`, `orders_db` en el Postgres externo.
2. Se levantan `auth-service`, `catalog-service`, `orders-service` (crean sus tablas al arrancar).
3. Se levanta el `gateway` (nginx) en el puerto `8090`.
4. Se compila y sirve el `frontend` Flutter Web en el puerto `8091`.

Accesos:
- App web: http://localhost:8091
- API (gateway): http://localhost:8090/api

Para detener todo:

```bash
docker compose down
```

## Endpoints principales (a través del gateway)

| Método | Ruta                   | Descripción                              | Auth |
|--------|------------------------|-------------------------------------------|------|
| POST   | /api/auth/register     | Registrar usuario (name, email, password) | No   |
| POST   | /api/auth/login        | Login (email, password) → devuelve JWT    | No   |
| GET    | /api/auth/me           | Perfil del usuario (nombre, email, teléfono, dirección) | Sí |
| PUT    | /api/auth/me           | Actualizar perfil (name, phone, address)   | Sí   |
| GET    | /api/products          | Listar productos                           | No   |
| GET    | /api/products/:id      | Detalle de producto                        | No   |
| POST   | /api/products          | Crear producto                             | Sí   |
| PUT    | /api/products/:id      | Actualizar producto                        | Sí   |
| DELETE | /api/products/:id      | Eliminar producto                          | Sí   |
| POST   | /api/orders            | Crear pedido (items del carrito)           | Sí   |
| GET    | /api/orders            | Listar pedidos del usuario                 | Sí   |
| GET    | /api/orders/:id        | Detalle de un pedido                       | Sí   |

Los endpoints protegidos requieren el header `Authorization: Bearer <token>` obtenido en
`login`/`register`.

## Desarrollo del frontend Flutter fuera de Docker

```bash
cd frontend
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8090/api
```

Si el gateway corre en otra máquina o IP, ajusta `API_BASE_URL` acorde.

## Desarrollo de un microservicio fuera de Docker

Cada servicio en `backend/<servicio>` es un proyecto Node.js independiente:

```bash
cd backend/auth-service
npm install
DB_HOST=192.168.100.14 DB_PORT=5432 DB_USER=postgres DB_PASSWORD=123 DB_NAME=auth_db JWT_SECRET=dev npm start
```

## Estructura del proyecto

```
tienda_online/
├── docker-compose.yml
├── .env
├── db/                      # scripts de creación de bases de datos + contenedor db-init
├── backend/
│   ├── auth-service/
│   ├── catalog-service/
│   ├── orders-service/
│   └── gateway/             # nginx reverse proxy
└── frontend/                # app Flutter (Web + Android)
    └── lib/
        ├── main.dart
        ├── api_service.dart
        ├── auth_provider.dart
        ├── cart_provider.dart
        ├── models.dart
        └── screens/
```

## 👨‍💻 Autor

Miguel Villalba
Desarrollador Full Stack
✉️ mike.mavc27@gmail.com

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más detalles.

