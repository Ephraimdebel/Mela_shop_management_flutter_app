const express = require("express");
const router = express.Router();
const categoryController = require("../controllers/category.controller");
const authMiddleware = require("../middlewares/auth.middleware");

// Add new category
router.post("/", authMiddleware.verifyToken, categoryController.createCategory);

// Get all categories
router.get("/", authMiddleware.verifyToken, categoryController.listCategories);

module.exports = router;
