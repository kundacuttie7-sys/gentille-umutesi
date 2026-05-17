# User Management System - CRUD Operations with Authentication & Authorization

A complete Node.js/Express backend system implementing CRUD operations, user authentication with JWT, and role-based authorization using **ES7 (ES2016)** features.

## Features Implemented

### 1. CRUD Operations
- ✅ **CREATE** - Add new users
- ✅ **READ** - Retrieve users (all users or by ID)
- ✅ **UPDATE** - Update user information
- ✅ **DELETE** - Remove users

### 2. User Registration & Login
- ✅ **Registration Endpoint** - Register new users with encrypted passwords
- ✅ **Password Encryption** - Using bcrypt (10 salt rounds)
- ✅ **Login Endpoint** - Authenticate users and generate JWT tokens
- ✅ **Password Verification** - Secure password comparison

### 3. Authentication
- ✅ **JWT Middleware** - Protects private routes
- ✅ **Token Validation** - Verifies token authenticity and expiration
- ✅ **Authorization Header** - `Authorization: Bearer <token>`
- ✅ **Error Handling** - Proper error messages for expired/invalid tokens

### 4. Role-Based Authorization
- ✅ **Admin Role** - Access all resources
- ✅ **Trainer Role** - Access trainer resources only
- ✅ **Trainee Role** - Access only personal resources

### 5. Access Control Examples
- ✅ Trainer A cannot edit Trainer B resources
- ✅ Trainee A cannot delete Trainee B profile
- ✅ Admin can manage all users and assign roles

## Project Structure

```
backend/
├── config/
│   └── db.js                    # MySQL database connection pool
├── controllers/
│   └── usercontroller.js        # All CRUD operations & auth logic
├── middleware/
│   ├── authMiddleware.js        # JWT verification middleware
│   └── roleMiddleware.js        # Role-based authorization
├── routes/
│   └── userRoutes.js            # API endpoints
├── server.js                    # Express app setup
├── database.sql                 # Database schema
├── .env                         # Environment variables
└── package.json                 # Dependencies
```

## Setup Instructions

### 1. Install Dependencies
```bash
npm install
```

### 2. Create Database
Execute the SQL file in your MySQL client:
```bash
mysql -u root < database.sql
```

Or manually create the database and table:
```sql
CREATE DATABASE trainer;
USE trainer;
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('Admin', 'Trainer', 'Trainee') NOT NULL DEFAULT 'Trainee',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### 3. Configure Environment Variables (.env)
```
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=trainer
JWT_SECRET=your_secret_key_here
```

### 4. Start the Server
```bash
npm start
# or for development with auto-reload
npx nodemon server.js
```

## API Endpoints

### Authentication Routes (No token required)

#### 1. Register User
```
POST /api/auth/register
Content-Type: application/json

{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "secure_password",
  "role": "Trainee"
}

Response: 201
{
  "message": "User registered successfully",
  "user": {
    "username": "john_doe",
    "email": "john@example.com",
    "role": "Trainee"
  }
}
```

#### 2. Login
```
POST /api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "secure_password"
}

Response: 200
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "role": "Trainee"
  }
}
```

### CRUD Routes (Token required)

All CRUD endpoints require JWT token in Authorization header:
```
Authorization: Bearer <token_from_login>
```

#### 3. Create User (Admin only)
```
POST /api/users
Authorization: Bearer <admin_token>
Content-Type: application/json

{
  "username": "jane_trainer",
  "email": "jane@example.com",
  "password": "secure_password",
  "role": "Trainer"
}

Response: 201
{
  "message": "User created successfully",
  "userId": 2,
  "user": {
    "username": "jane_trainer",
    "email": "jane@example.com",
    "role": "Trainer"
  }
}
```

#### 4. Get All Users (Admin only)
```
GET /api/users
Authorization: Bearer <admin_token>

Response: 200
{
  "message": "Users retrieved successfully",
  "count": 3,
  "users": [
    {
      "id": 1,
      "username": "john_doe",
      "email": "john@example.com",
      "role": "Trainee",
      "created_at": "2026-05-17T10:30:00Z"
    },
    ...
  ]
}
```

#### 5. Get User by ID
```
GET /api/users/1
Authorization: Bearer <token>

Response: 200
{
  "message": "User retrieved successfully",
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "role": "Trainee",
    "created_at": "2026-05-17T10:30:00Z"
  }
}
```

#### 6. Update User
```
PUT /api/users/1
Authorization: Bearer <token>
Content-Type: application/json

{
  "username": "john_updated",
  "email": "john_new@example.com"
}

Response: 200
{
  "message": "User updated successfully"
}
```

#### 7. Delete User
```
DELETE /api/users/1
Authorization: Bearer <token>

Response: 200
{
  "message": "User deleted successfully"
}
```

### Role-Based Dashboard Routes

#### 8. Admin Dashboard (Admin only)
```
GET /api/admin/dashboard
Authorization: Bearer <admin_token>

Response: 200
{
  "message": "Welcome Admin",
  "user": {
    "id": 1,
    "email": "admin@example.com",
    "role": "Admin"
  }
}
```

#### 9. Trainer Dashboard (Trainer only)
```
GET /api/trainer/dashboard
Authorization: Bearer <trainer_token>

Response: 200
{
  "message": "Welcome Trainer",
  "user": {
    "id": 2,
    "email": "trainer@example.com",
    "role": "Trainer"
  }
}
```

#### 10. Trainee Dashboard (Trainee only)
```
GET /api/trainee/dashboard
Authorization: Bearer <trainee_token>

Response: 200
{
  "message": "Welcome Trainee",
  "user": {
    "id": 3,
    "email": "trainee@example.com",
    "role": "Trainee"
  }
}
```

## Authorization Rules Implemented

### Admin Role
- ✅ Can create new users
- ✅ Can view all users
- ✅ Can update any user profile
- ✅ Can delete any user account
- ✅ Can change user roles
- ✅ Can access admin dashboard

### Trainer Role
- ✅ Can view only their own profile
- ✅ Can update only their own profile
- ✅ Can delete only their own account
- ✅ **Cannot** edit other trainer's resources
- ✅ Can access trainer dashboard

### Trainee Role
- ✅ Can view only their own profile
- ✅ Can update only their own profile
- ✅ Can delete only their own account
- ✅ **Cannot** access other trainee's profile
- ✅ Can access trainee dashboard

## Security Features Implemented

1. **Password Encryption**
   - Bcrypt with 10 salt rounds
   - Passwords never stored in plain text
   - Secure password comparison using bcrypt.compare()

2. **JWT Token**
   - Token includes: user id, email, and role
   - Token expiration: 24 hours
   - Secret key stored in environment variables

3. **Authorization Middleware**
   - Validates JWT token on protected routes
   - Prevents unauthorized access
   - Proper error messages for expired/invalid tokens

4. **Role-Based Access Control**
   - Users can only access their own resources
   - Trainers cannot access other trainers' data
   - Trainees cannot access other trainees' data
   - Admin can access and manage all resources

## ES7 Features Used

- ✅ Arrow functions (`=>`)
- ✅ Async/await for asynchronous operations
- ✅ Template literals (`` ` ``)
- ✅ Destructuring (object and array)
- ✅ Const/let for variable declarations
- ✅ Default parameters
- ✅ Spread operator
- ✅ Classes (in bcrypt and jwt libraries)

## Testing with cURL or Postman

### 1. Register a User
```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "password123",
    "role": "Trainee"
  }'
```

### 2. Login
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### 3. Get User (with token)
```bash
curl -X GET http://localhost:5000/api/users/1 \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## Key Learnings for Trainees

1. **CRUD Operations**
   - CREATE: INSERT INTO database
   - READ: SELECT FROM database
   - UPDATE: UPDATE database records
   - DELETE: DELETE FROM database

2. **Password Security**
   - Never store plain text passwords
   - Use bcrypt for hashing
   - Use bcrypt.compare() for verification
   - Salt rounds: 10 is standard

3. **JWT Authentication**
   - Token structure: Header.Payload.Signature
   - Token contains: user data and role
   - Always validate token before accessing protected resources
   - Store token on client-side (localStorage or cookie)

4. **Authorization**
   - Check user role before granting access
   - Prevent cross-user data access
   - Implement resource ownership checks
   - Admin should have highest privileges

5. **Error Handling**
   - Return appropriate HTTP status codes
   - Provide clear error messages
   - Never expose sensitive information in error messages

## Database Queries Explained

### Insert (CREATE)
```javascript
INSERT INTO users (username, email, password, role) VALUES (?, ?, ?, ?)
// Parameters: [username, email, hashedPassword, role]
```

### Select (READ)
```javascript
SELECT id, username, email, role FROM users WHERE email = ?
// Parameters: [email]
```

### Update (UPDATE)
```javascript
UPDATE users SET username = ?, email = ? WHERE id = ?
// Parameters: [newUsername, newEmail, userId]
```

### Delete (DELETE)
```javascript
DELETE FROM users WHERE id = ?
// Parameters: [userId]
```

## Environment Variables Explanation

- `PORT` - Server port (default: 5000)
- `DB_HOST` - MySQL server hostname (localhost)
- `DB_USER` - MySQL username (root)
- `DB_PASSWORD` - MySQL password
- `DB_NAME` - Database name (trainer)
- `JWT_SECRET` - Secret key for signing JWT tokens

## Common Error Codes

| Status Code | Meaning |
|------------|---------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request (missing fields) |
| 401 | Unauthorized (invalid token/credentials) |
| 403 | Forbidden (insufficient permissions) |
| 404 | Not Found (user doesn't exist) |
| 409 | Conflict (email already exists) |
| 500 | Server Error |

## Running in Production

1. Set `NODE_ENV=production`
2. Use strong `JWT_SECRET`
3. Enable HTTPS
4. Use database connection pooling
5. Implement rate limiting
6. Add logging and monitoring
7. Use environment-specific configurations

## Additional Resources

- [Express.js Documentation](https://expressjs.com/)
- [Bcrypt Documentation](https://github.com/kelektiv/node.bcrypt.js)
- [JWT (jsonwebtoken) Documentation](https://github.com/auth0/node-jsonwebtoken)
- [MySQL2 Documentation](https://github.com/sidorares/node-mysql2)
- [OWASP Security Guidelines](https://owasp.org/)

## License

ISC
