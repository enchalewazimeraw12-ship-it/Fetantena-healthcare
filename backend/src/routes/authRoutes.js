const express = require('express');
const router = express.Router();
const { register, login, getMe } = require('../controllers/authController');
const { verifyToken } = require('../middleware/authMiddleware');
const upload = require('../middleware/uploadMiddleware');

router.post('/register', upload.single('license_document'), register);
router.post('/login', login);
router.get('/me', verifyToken, getMe);

module.exports = router;