const conn = require("../config/db.config");

// Add a new category
async function addCategory(userId,name) {
  if (!name) throw new Error("Category name is required");

  // Check if category already exists
  // lets change it to lowercase and check if there is any existing category with the same name ignoring case 
  const existing = await conn.query(
    "SELECT * FROM categories WHERE LOWER(name) = LOWER(?)",
    [name]
  );
  if (existing.length > 0) {
    throw new Error("Category already exists");
  }

  // Insert new category
  const result = await conn.query(
    "INSERT INTO categories (user_id,name, created_at, updated_at) VALUES (?,?, NOW(), NOW())",
    [userId,name]
  );

  console.log("result ", result);

  return { id: result.insertId, name };
}

// Get all categories
async function getCategories(userId) {
  const rows = await conn.query("SELECT * FROM categories WHERE user_id = ? ORDER BY name ASC", [userId]);
  return rows;
}

module.exports = {
  addCategory,
  getCategories,
};
