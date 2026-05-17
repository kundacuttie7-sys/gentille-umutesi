const express = require('express');
const router = express.Router();
const userController = require('../controllers/usercontroller');
const authMiddleware = require('../middleware/authMiddleware');
const {
  adminOnly,
  trainerOnly,
  traineeOnly,
  checkResourceOwnership,
  checkTrainerAccess
} = require('../middleware/roleMiddleware');

// ============ AUTH ROUTES (No authentication required) ============

// POST /api/auth/register - Register new user
router.post('/auth/register', userController.register);

// POST /api/auth/login - User login
router.post('/auth/login', userController.login);

// ============ CRUD ROUTES (Authentication required) ============

// POST /api/users - Create new user (Admin only)
router.post('/users', authMiddleware, adminOnly, userController.createUser);

// GET /api/users - Get all users (Admin only)
router.get('/users', authMiddleware, adminOnly, userController.getAllUsers);

// GET /api/users/:id - Get user by ID (Own profile or Admin)
router.get('/users/:id', authMiddleware, checkTrainerAccess, userController.getUserById);

// PUT /api/users/:id - Update user (Own profile or Admin)
router.put('/users/:id', authMiddleware, checkTrainerAccess, userController.updateUser);

// DELETE /api/users/:id - Delete user (Own profile or Admin)
router.delete('/users/:id', authMiddleware, checkTrainerAccess, userController.deleteUser);

// ============ ROLE-SPECIFIC ROUTES ============

// Admin-only route example
router.get('/admin/dashboard', authMiddleware, adminOnly, (req, res) => {
  res.status(200).json({
    message: 'Welcome Admin',
    user: req.user
  });
});

// Trainer-only route example
router.get('/trainer/dashboard', authMiddleware, trainerOnly, (req, res) => {
  res.status(200).json({
    message: 'Welcome Trainer',
    user: req.user
  });
});

// Trainee-only route example
router.get('/trainee/dashboard', authMiddleware, traineeOnly, (req, res) => {
  res.status(200).json({
    message: 'Welcome Trainee',
    user: req.user
  });
});

module.exports = router;
