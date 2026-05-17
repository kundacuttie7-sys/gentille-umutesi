-- Create database (if not exists)
CREATE DATABASE IF NOT EXISTS trainer;

-- Use the database
USE trainer;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('Admin', 'Trainer', 'Trainee') NOT NULL DEFAULT 'Trainee',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email (email),
  INDEX idx_role (role)
);

-- Optional: Add sample data for testing
INSERT INTO users (username, email, password, role) VALUES
('admin_user', 'admin@example.com', '$2b$10$...', 'Admin'),
 ('trainer_user', 'trainer@example.com', '$2b$10$...', 'Trainer'),
('trainee_user', 'trainee@example.com', '$2b$10$...', 'Trainee');

-- Notes:
-- 1. Password must be encrypted using bcrypt (10 salt rounds)
-- 2. Use generated passwords when inserting sample data
-- 3. Timestamps are automatically managed by the database
-- 4. Indexes improve query performance for email and role lookups
