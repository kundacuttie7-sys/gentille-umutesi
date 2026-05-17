// Role-Based Authorization Middleware
// Restrict access based on user role

// Admin can access all resources
const adminOnly = (req, res, next) => {
  if (req.user.role !== 'Admin') {
    return res.status(403).json({
      message: 'Access denied. Admin privileges required'
    });
  }
  next();
};

// Trainer can access trainer resources and their own data
const trainerOnly = (req, res, next) => {
  if (req.user.role !== 'Trainer' && req.user.role !== 'Admin') {
    return res.status(403).json({
      message: 'Access denied. Trainer privileges required'
    });
  }
  next();
};

// Trainee can access only their own data
const traineeOnly = (req, res, next) => {
  if (req.user.role !== 'Trainee' && req.user.role !== 'Admin') {
    return res.status(403).json({
      message: 'Access denied. Trainee privileges required'
    });
  }
  next();
};

// Check if user can access specific resource (prevent cross-user access)
const checkResourceOwnership = (req, res, next) => {
  const resourceUserId = parseInt(req.params.id);
  const currentUserId = req.user.id;
  const currentUserRole = req.user.role;

  // Admin can access any resource
  if (currentUserRole === 'Admin') {
    return next();
  }

  // Other roles can only access their own resources
  if (resourceUserId !== currentUserId) {
    return res.status(403).json({
      message: 'You can only access your own resources'
    });
  }

  next();
};

// Trainer cannot access other trainer's resources
const checkTrainerAccess = (req, res, next) => {
  const resourceUserId = parseInt(req.params.id);
  const currentUserId = req.user.id;
  const currentUserRole = req.user.role;

  // Admin can access any resource
  if (currentUserRole === 'Admin') {
    return next();
  }

  // Trainer cannot access other trainer's resources
  if (currentUserRole === 'Trainer' && resourceUserId !== currentUserId) {
    return res.status(403).json({
      message: 'Trainer A cannot edit Trainer B resources'
    });
  }

  // Trainee cannot access other trainee's resources
  if (currentUserRole === 'Trainee' && resourceUserId !== currentUserId) {
    return res.status(403).json({
      message: 'Trainee A cannot access Trainee B profile'
    });
  }

  next();
};

module.exports = {
  adminOnly,
  trainerOnly,
  traineeOnly,
  checkResourceOwnership,
  checkTrainerAccess
};
