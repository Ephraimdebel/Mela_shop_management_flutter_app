const express = require('express');
const router = express.Router();
const authController = require('../controllers/auth.controller');
const authMiddleware = require('../middlewares/auth.middleware');
console.log("here in route ")
router.post('/signup', authController.signUp);
router.post('/login', authController.signIn);
router.get('/me', authMiddleware.verifyToken, authController.getSignedInUser);

module.exports = router;
