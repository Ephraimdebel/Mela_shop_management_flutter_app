const categoryService = require("../services/category.service");

// POST /categories
async function createCategory(req, res) {
  try {
    const userId = req.user.userId
    const { name } = req.body;
    console.log("name ", name)
    const category = await categoryService.addCategory(userId,name);
    res.status(201).json({
      success: true,
      message: "Category created successfully",
      data: category,
    });
  } catch (err) {
    res.status(400).json({
      success: false,
      message: err.message,
    });
  }
}

// GET /categories
async function listCategories(req, res) {
  const userId = req.user.userId;
  try {
    const categories = await categoryService.getCategories(userId);
    res.status(200).json({
      success: true,
      data: categories,
    });
  } catch (err) {
    res.status(500).json({
      success: false,
      message: err.message,
    });
  }
}

module.exports = {
  createCategory,
  listCategories,
};
