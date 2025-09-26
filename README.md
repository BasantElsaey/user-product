# User Product Management API

![Node.js](https://img.shields.io/badge/Node.js-v22-green) ![Express](https://img.shields.io/badge/Express-v4.18.2-blue) ![Prisma](https://img.shields.io/badge/Prisma-v5.20.0-purple) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue) ![Docker](https://img.shields.io/badge/Docker-v27.3.1-blue)

A robust and scalable RESTful API built with Node.js, Express, TypeScript, and Prisma for managing users, products, orders, and payment methods. It uses PostgreSQL as the database, JWT for authentication, Stripe for payments, and Docker for containerized deployment.

## Table of Contents
- [Project Overview](#project-overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [API Endpoints](#api-endpoints)
  - [Authentication](#authentication)
  - [Products](#products)
  - [Orders](#orders)
  - [Payment Methods](#payment-methods)
- [Setup Instructions](#setup-instructions)
  - [Local Setup](#local-setup)
  - [Docker Setup](#docker-setup)
- [Running the Application](#running-the-application)
- [Testing the API](#testing-the-api)
- [Key Files](#key-files)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## Project Overview
This project is a backend API for managing user authentication, product inventory, order processing, and payment methods. It supports secure user signup/login with JWT, product CRUD operations (admin-only for create/delete), order creation, and Stripe payment method integration. TypeScript ensures type safety, Prisma handles database operations, and Docker provides a consistent deployment environment.

## Features
- **User Management**: Secure signup/login with JWT and role-based access (user/admin).
- **Product Management**: CRUD operations for products, with admin-only restrictions for create/delete.
- **Order Management**: Create and view orders linked to users and products.
- **Payment Integration**: Add and manage Stripe payment methods.
- **Database**: PostgreSQL with Prisma ORM for schema management and migrations.
- **Containerization**: Docker and Docker Compose for easy deployment.
- **Testing**: Jest and Supertest for unit and integration tests.
- **Security**: Password hashing with bcrypt and input validation with Zod.

## Tech Stack
- **Backend**: Node.js, Express, TypeScript
- **Database**: PostgreSQL, Prisma
- **Authentication**: JWT, bcrypt
- **Payment**: Stripe
- **Containerization**: Docker, Docker Compose
- **Testing**: Jest, Supertest
- **Linting/Formatting**: ESLint, Prettier

## Prerequisites
- **Node.js**: v22 or higher
- **Docker**: Docker Desktop v27.3.1 or higher
- **PostgreSQL**: v16 (for local setup without Docker)
- **Postman**: For API testing
- **Stripe Account**: For payment integration (optional)

## Project Structure
```
├── src/
│   ├── config/
│   │   └── prisma.ts        # Prisma client setup
│   ├── controllers/         # Request handlers
│   │   ├── authController.ts
│   │   ├── productController.ts
│   │   ├── orderController.ts
│   │   └── paymentController.ts
│   ├── middlewares/         # Middleware
│   │   ├── authMiddleware.ts
│   │   └── errorMiddleware.ts
│   ├── routes/              # API routes
│   │   ├── authRoutes.ts
│   │   ├── productRoutes.ts
│   │   ├── orderRoutes.ts
│   │   └── paymentRoutes.ts
│   ├── services/            # Business logic
│   │   ├── authService.ts
│   │   ├── productService.ts
│   │   ├── orderService.ts
│   │   └── paymentService.ts
│   └── app.ts               # Main Express app
├── prisma/
│   ├── migrations/          # Database migrations
│   ├── schema.prisma        # Prisma schema
│   └── seed.ts              # Database seeder
├── .env                     # Environment variables
├── Dockerfile               # Docker build instructions
├── docker-compose.yml       # Docker Compose configuration
├── package.json             # Dependencies and scripts
├── tsconfig.json            # TypeScript configuration
└── README.md                # Project documentation
```

## API Endpoints

### Authentication
#### `POST /auth/signup`
- **Description**: Register a new user.
- **Request Body**:
  ```json
  {
    "email": "test@example.com",
    "password": "pass12345"
  }
  ```
- **Response**:
  - **201 Created**:
    ```json
    {
      "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
    }
    ```
  - **400 Bad Request**: If email exists or input is invalid.
    ```json
    { "error": "Email already exists" }
    ```

#### `POST /auth/login`
- **Description**: Log in a user and return a JWT.
- **Request Body**:
  ```json
  {
    "email": "test@example.com",
    "password": "pass12345"
  }
  ```
- **Response**:
  - **200 OK**:
    ```json
    {
      "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
    }
    ```
  - **401 Unauthorized**: If credentials are invalid.
    ```json
    { "error": "Invalid credentials" }
    ```

### Products
#### `GET /products`
- **Description**: Retrieve all products.
- **Headers**: None
- **Response**:
  - **200 OK**:
    ```json
    [
      {
        "id": 1,
        "name": "Laptop",
        "price": 999.99,
        "stock": 50,
        "createdAt": "2025-09-26T18:15:00Z",
        "updatedAt": "2025-09-26T18:15:00Z"
      },
      ...
    ]
    ```

#### `POST /products`
- **Description**: Create a new product (admin-only).
- **Headers**: `Authorization: Bearer <admin_token>`
- **Request Body**:
  ```json
  {
    "name": "Laptop",
    "price": 999.99,
    "stock": 50
  }
  ```
- **Response**:
  - **201 Created**:
    ```json
    {
      "id": 1,
      "name": "Laptop",
      "price": 999.99,
      "stock": 50,
      "createdAt": "2025-09-26T18:15:00Z",
      "updatedAt": "2025-09-26T18:15:00Z"
    }
    ```
  - **401 Unauthorized**: If not admin or token invalid.
    ```json
    { "error": "Unauthorized" }
    ```

#### `PUT /products/:id`
- **Description**: Update a product (admin-only).
- **Headers**: `Authorization: Bearer <admin_token>`
- **Request Body**:
  ```json
  {
    "name": "Updated Laptop",
    "price": 1099.99,
    "stock": 40
  }
  ```
- **Response**:
  - **200 OK**:
    ```json
    {
      "id": 1,
      "name": "Updated Laptop",
      "price": 1099.99,
      "stock": 40,
      "createdAt": "2025-09-26T18:15:00Z",
      "updatedAt": "2025-09-26T18:30:00Z"
    }
    ```
  - **404 Not Found**: If product ID doesn’t exist.
    ```json
    { "error": "Product not found" }
    ```

#### `DELETE /products/:id`
- **Description**: Delete a product (admin-only).
- **Headers**: `Authorization: Bearer <admin_token>`
- **Response**:
  - **204 No Content**: On success.
  - **404 Not Found**: If product ID doesn’t exist.
    ```json
    { "error": "Product not found" }
    ```

### Orders
#### `POST /orders`
- **Description**: Create a new order.
- **Headers**: `Authorization: Bearer <user_token>`
- **Request Body**:
  ```json
  {
    "productId": 1,
    "quantity": 2
  }
  ```
- **Response**:
  - **201 Created**:
    ```json
    {
      "id": 1,
      "userId": 1,
      "productId": 1,
      "quantity": 2,
      "total": 1999.98,
      "status": "pending",
      "createdAt": "2025-09-26T18:15:00Z",
      "updatedAt": "2025-09-26T18:15:00Z"
    }
    ```
  - **400 Bad Request**: If stock is insufficient.
    ```json
    { "error": "Insufficient stock" }
    ```

#### `GET /orders`
- **Description**: Retrieve authenticated user’s orders.
- **Headers**: `Authorization: Bearer <user_token>`
- **Response**:
  - **200 OK**:
    ```json
    [
      {
        "id": 1,
        "userId": 1,
        "productId": 1,
        "quantity": 2,
        "total": 1999.98,
        "status": "pending",
        "createdAt": "2025-09-26T18:15:00Z",
        "updatedAt": "2025-09-26T18:15:00Z"
      },
      ...
    ]
    ```

### Payment Methods
#### `POST /users/me/payment-methods`
- **Description**: Add a Stripe payment method.
- **Headers**: `Authorization: Bearer <user_token>`
- **Request Body**:
  ```json
  {
    "stripePaymentMethodId": "pm_1J..."
  }
  ```
- **Response**:
  - **201 Created**:
    ```json
    {
      "id": 1,
      "userId": 1,
      "stripePaymentMethodId": "pm_1J...",
      "createdAt": "2025-09-26T18:15:00Z",
      "updatedAt": "2025-09-26T18:15:00Z"
    }
    ```
  - **400 Bad Request**: If payment method is invalid.
    ```json
    { "error": "Invalid payment method" }
    ```

#### `GET /users/me/payment-methods`
- **Description**: Retrieve authenticated user’s payment methods.
- **Headers**: `Authorization: Bearer <user_token>`
- **Response**:
  - **200 OK**:
    ```json
    [
      {
        "id": 1,
        "userId": 1,
        "stripePaymentMethodId": "pm_1J...",
        "createdAt": "2025-09-26T18:15:00Z",
        "updatedAt": "2025-09-26T18:15:00Z"
      },
      ...
    ]
    ```

## Setup Instructions

### Local Setup
1. **Clone the Repository** (if applicable):
   ```bash
   git clone <repository-url>
   cd nodejs-interview
   ```

2. **Install Dependencies**:
   ```powershell
   rmdir /s /q node_modules
   del package-lock.json
   npm install
   ```

3. **Set Up Environment Variables**:
   Create a `.env` file in `D:\Nodejs - Interview`:
   ```plaintext
   PORT=3000
   DATABASE_URL=
   JWT_SECRET=
   ```

4. **Start PostgreSQL Locally**:
   ```powershell
   docker run -d -p 5432:5432 -e POSTGRES_USER= -e POSTGRES_PASSWORD= -e POSTGRES_DB= postgres:16
   ```

5. **Generate Prisma Client**:
   ```powershell
   npm run generate
   ```

6. **Run Database Migrations**:
   ```powershell
   npm run migrate
   ```

7. **Seed the Database**:
   ```powershell
   npm run seed
   ```

### Docker Setup
1. **Ensure Docker Desktop is Running**:
   ```powershell
   docker --version
   docker-compose --version
   ```

2. **Set Up Environment Variables**:
   Update `.env` for Docker:
   ```plaintext
   PORT=3000
   DATABASE_URL=
   JWT_SECRET=h
   ```

3. **Verify `Dockerfile`**:
   Ensure `D:\Nodejs - Interview\Dockerfile` exists:
   ```dockerfile
   # Build stage
   FROM node:22-alpine AS builder
   WORKDIR /app
   COPY package*.json ./
   RUN npm install
   COPY . .
   RUN npm run build
   RUN npm run generate

   # Runtime stage
   FROM node:22-alpine
   WORKDIR /app
   COPY --from=builder /app/dist ./dist
   COPY package*.json ./
   COPY prisma ./prisma
   RUN npm install --only=production
   ENV NODE_ENV=production
   CMD ["sh", "-c", "npx prisma migrate deploy && node --experimental-specifier-resolution=node dist/app.js"]
   ```

4. **Verify `docker-compose.yml`**:
   Ensure `D:\Nodejs - Interview\docker-compose.yml` exists:
   ```yaml
   services:
     db:
       image: postgres:16
       restart: always
       environment:
         POSTGRES_USER: 
         POSTGRES_PASSWORD:
         POSTGRES_DB: 
       ports:
         - '5432:5432'
       volumes:
         - pgdata:/var/lib/postgresql/data
     app:
       build: .
       restart: always
       depends_on:
         - db
       environment:
         NODE_ENV: production
         DATABASE_URL:
         PORT: 3000
         JWT_SECRET:
         STRIPE_SECRET_KEY: 
       ports:
         - '3000:3000'
   volumes:
     pgdata:
   ```

## Running the Application

### Locally
1. **Build the TypeScript Code**:
   ```powershell
   npm run build
   ```

2. **Start the Server**:
   ```powershell
   npm start
   ```

3. **Development with Hot-Reload**:
   ```powershell
   npm run dev
   ```

   **Expected Output**:
   ```
   Server on port 3000 (development)
   DB connected (development)
   ```

### With Docker
1. **Build and Run**:
   ```powershell
   docker-compose up --build
   ```

   **Expected Output**:
   ```
   Building app
   ...
   db_1  | PostgreSQL init process complete; ready for start up.
   app_1 | Running prisma migrate deploy
   app_1 | Server on port 3000 (production)
   app_1 | DB connected (production)
   ```

2. **Seed the Database**:
   ```powershell
   docker-compose exec app npm run seed
   ```

3. **Stop Containers**:
   ```powershell
   docker-compose down -v
   ```

## Testing the API
Use Postman to test the API at `http://localhost:3000`. Example requests:

1. **Signup**:
   - **URL**: `POST /auth/signup`
   - **Body**:
     ```json
     {"email": "test@example.com", "password": "pass12345"}
     ```
   - **Expected Response**: `201 Created`, returns JWT token.

2. **Login**:
   - **URL**: `POST /auth/login`
   - **Body**:
     ```json
     {"email": "admin@example.com", "password": "pass12345"}
     ```
   - **Expected Response**: `200 OK`, returns JWT token.

3. **Create Product (Admin)**:
   - **URL**: `POST /products`
   - **Headers**: `Authorization: Bearer <admin_token>`
   - **Body**:
     ```json
     {"name": "Laptop", "price": 999.99, "stock": 50}
     ```
   - **Expected Response**: `201 Created`, returns product details.

Run automated tests:
```powershell
npm test
# or in Docker
docker-compose exec app npm test
```

## Key Files
Below are key implementation files for reference:

### `src/routes/auth.routes.ts`
```typescript
import { Router } from 'express';
import { signup, login } from '../controllers/authController.js';

const router = Router();

router.post('/signup', signup);
router.post('/login', login);

export default router;
```

### `src/routes/product.routes.ts`
```typescript
import { Router } from 'express';
import { getProducts, createProduct, updateProduct, deleteProduct } from '../controllers/productController.js';
import { authMiddleware, adminMiddleware } from '../middlewares/authMiddleware.js';

const router = Router();

router.get('/', getProducts);
router.post('/', authMiddleware, adminMiddleware, createProduct);
router.put('/:id', authMiddleware, adminMiddleware, updateProduct);
router.delete('/:id', authMiddleware, adminMiddleware, deleteProduct);

export default router;
```

### `src/routes/order.routes.ts`
```typescript
import { Router } from 'express';
import { createOrder, getOrders } from '../controllers/orderController.js';
import { authMiddleware } from '../middlewares/authMiddleware.js';

const router = Router();

router.post('/', authMiddleware, createOrder);
router.get('/', authMiddleware, getOrders);

export default router;
```

### `src/routes/payment.routes.ts`
```typescript
import { Router } from 'express';
import { addPaymentMethod, getPaymentMethods } from '../controllers/paymentController.js';
import { authMiddleware } from '../middlewares/authMiddleware.js';

const router = Router();

router.post('/', authMiddleware, addPaymentMethod);
router.get('/', authMiddleware, getPaymentMethods);

export default router;
```

### `prisma/seed.ts`
```typescript
import prisma from '../src/config/prisma.js';
import bcrypt from 'bcrypt';

async function main() {
  console.log('Seeding database...');

  const hashedPassword = await bcrypt.hash('pass12345', 10);

  await prisma.user.upsert({
    where: { email: 'admin@example.com' },
    update: {},
    create: {
      email: 'admin@example.com',
      password: hashedPassword,
      role: 'admin',
    },
  });

  await prisma.user.upsert({
    where: { email: 'test@example.com' },
    update: {},
    create: {
      email: 'test@example.com',
      password: hashedPassword,
      role: 'user',
    },
  });

  await prisma.product.upsert({
    where: { id: 1 },
    update: {},
    create: {
      name: 'Laptop',
      price: 999.99,
      stock: 50,
    },
  });

  console.log('Database seeded successfully');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

### `src/controllers/auth.controller.ts`
```typescript
import { Request, Response } from 'express';
import { z } from 'zod';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import prisma from '../config/prisma.js';

const signupSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});

export const signup = async (req: Request, res: Response) => {
  try {
    const { email, password } = signupSchema.parse(req.body);
    const hashedPassword = await bcrypt.hash(password, 10);
    const user = await prisma.user.create({
      data: { email, password: hashedPassword, role: 'user' },
    });
    const token = jwt.sign({ userId: user.id, role: user.role }, process.env.JWT_SECRET!);
    res.status(201).json({ token });
  } catch (error) {
    res.status(400).json({ error: 'Email already exists or invalid input' });
  }
};

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = signupSchema.parse(req.body);
    const user = await prisma.user.findUnique({ where: { email } });
    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }
    const token = jwt.sign({ userId: user.id, role: user.role }, process.env.JWT_SECRET!);
    res.status(200).json({ token });
  } catch (error) {
    res.status(400).json({ error: 'Invalid input' });
  }
};
```

### `src/middlewares/auth.middleware.ts`
```typescript
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

export const authMiddleware = (req: Request, res: Response, next: NextFunction) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'No token provided' });

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET!) as { userId: number; role: string };
    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({ error: 'Invalid token' });
  }
};

export const adminMiddleware = (req: Request, res: Response, next: NextFunction) => {
  if (req.user?.role !== 'admin') {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  next();
};
```

## Troubleshooting
- **Prisma Error** (`@prisma/client did not initialize`):
  - Run:
    ```powershell
    npm run generate
    ```
  - Verify `node_modules/@prisma/client` contains `index.js`.

- **ts-node-dev Error** (`no script to run provided`):
  - Ensure `src/app.ts` exists.
  - Try:
    ```powershell
    npx ts-node-dev --respawn --transpile-only --esm src/app.ts
    ```

- **Docker Image Pull Error**:
  - Retry:
    ```powershell
    docker pull postgres:16
    ```
  - Clear cache:
    ```powershell
    docker system prune -a
    ```

- **Docker Compose Volume Error**:
  - Verify `docker-compose.yml` syntax, especially `volumes`.

- **Logs**:
  - Check:
    ```powershell
    docker-compose logs
    ```

## Contributing
1. Fork the repository.
2. Create a feature branch: `git checkout -b feature-name`.
3. Commit changes: `git commit -m 'Add feature'`.
4. Push to the branch: `git push origin feature-name`.
5. Open a pull request.

## License
MIT License. See [LICENSE](LICENSE) for details.