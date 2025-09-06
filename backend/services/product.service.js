const conn = require("../config/db.config");
console.log("here ")
// Add product
async function addProduct(product, userId) {
  const { name, price, buyPrice, quantity, categoryId } = product;
  console.log("here ", product, userId)
  const result = await conn.query(
    `INSERT INTO products 
    (user_id, name, price, buy_price, quantity, sold_quantity, is_saled, category_id, created_at) 
    VALUES (?, ?, ?, ?, ?, 0, false, ?, NOW())`,
    [userId, name, price, buyPrice, quantity, categoryId]
  );
  
  console.log("result ", result)
  return { id: result.insertId, ...product, sold_quantity: 0, is_saled: false };
}

// Get all products for a user
async function getProducts(userId) {
  const rows = await conn.query(
    `
    SELECT 
      p.id,
      p.name,
      p.price,
      p.buy_price,
      p.quantity,
      p.sold_quantity,
      p.is_saled,
      c.name AS type,
      p.category_id,
      p.created_at AS createdAt
    FROM products p
    JOIN categories c ON p.category_id = c.id
    WHERE p.user_id = ?
    ORDER BY p.created_at DESC
    `,
    [userId]
  );

  return rows;
}



// Update product
async function updateProduct(product, userId) {
  try{

  
  const { id, name, price, buyPrice, quantity, isSaled, categoryId } = product;
// console.log("product ", product)
  await conn.query(
    `UPDATE products 
       SET name=?, price=?, buy_price=?, quantity=?, is_saled=?, category_id=? 
     WHERE id=? AND user_id=?`,
    [name, price, buyPrice, quantity, isSaled, categoryId, id, userId]);
    return product;
  } catch (e) {
    console.error("Error updating product: ", e);
    throw e;        
  }
}

// Delete product
async function deleteProduct(id, userId) {
  await conn.query('DELETE FROM products WHERE id=? AND user_id=?', [id, userId]);
}

// get product by id
async function getProductById(id, userId) {
  const rows = await conn.query(
    `SELECT 
      p.id,
      p.name,
      p.price,
      p.buy_price,
      p.quantity,
      p.sold_quantity,
      p.is_saled,
      c.name AS type,
      p.category_id,
      p.created_at AS createdAt
    FROM products p
    JOIN categories c ON p.category_id = c.id
    WHERE p.id = ? AND p.user_id = ?`,
    [id, userId]
  );

  if (rows.length === 0) throw new Error('Product not found');

  return rows[0];
}

// Sell product
async function sellProduct(productId, quantitySold, sellingPrice, userId) {
  // Get product first
  const rows= await conn.query(
    'SELECT * FROM products WHERE id=? AND user_id=?',
    [productId, userId]
  );

  if (rows.length === 0) throw new Error('Product not found');

  const product = rows[0];

  if (product.quantity - product.sold_quantity < quantitySold) {
    throw new Error('Not enough stock');
  }

  const updatedSoldQuantity = product.sold_quantity + quantitySold;
  const isSaled = updatedSoldQuantity >= product.quantity;

  // Update products table
  await conn.query(
    `UPDATE products 
       SET sold_quantity=?, is_saled=?, price=?, updated_at=NOW() 
     WHERE id=?`,
    [updatedSoldQuantity, isSaled, sellingPrice, productId]
  );

  // Insert into sold_products
  await conn.query(
    `INSERT INTO sold_products
       (product_id, user_id, name, price, buy_price, quantity, sold_quantity, is_saled, category_id, created_at, saled_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
    [
      product.id,
      userId,
      product.name,
      sellingPrice,
      product.buy_price,
      quantitySold,
      quantitySold,
      true,
      product.category_id,
      product.created_at
    ]
  );
}

async function getSoldProducts(userId) {
  const rows = await conn.query(
    `SELECT 
      p.id,
      p.name,
      p.price,
      p.buy_price,
      p.quantity,
      p.sold_quantity,
      p.is_saled,
      c.name AS type,
      p.category_id,
      p.saled_at AS saledAt,
      p.created_at AS createdAt
    FROM sold_products p
    JOIN categories c ON p.category_id = c.id
    WHERE p.user_id = ?
    ORDER BY p.saled_at DESC`,
    [userId]
  );
  return rows;
}

/**
 * Get daily stats for a given user
 * @param {number} userId
 * @returns {Promise<Object>}
 */
async function getDailyStats(userId) {
  const now = new Date();
  const startOfDay = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const endOfDay = new Date(startOfDay);
  endOfDay.setDate(endOfDay.getDate() + 1);

  // Query sold_products table for today's sales
  const rows = await conn.query(
    `SELECT price, buy_price, sold_quantity 
     FROM sold_products 
     WHERE user_id = ? AND saled_at >= ? AND saled_at < ?`,
    [userId, startOfDay, endOfDay]
  );

  let revenue = 0;
  let profit = 0;
  let totalUnitsSold = 0;

  for (const row of rows) {
    revenue += row.price * row.sold_quantity;
    profit += (row.price - row.buy_price) * row.sold_quantity;
    totalUnitsSold += row.sold_quantity;
  }

  return {
    revenue,
    profit,
    salesCount: rows.length,
    totalProductsSold: totalUnitsSold,
  };
}

async function getMonthlyStats(userId, month) {
  if (!userId) throw new Error("UserId is undefined");

  const year = new Date().getFullYear();
  const startOfMonth = new Date(year, month - 1, 1); // JS months 0-indexed
  const endOfMonth = new Date(year, month, 1); // next month

  const rows = await conn.query(
    `SELECT price, buy_price, sold_quantity
     FROM sold_products
     WHERE user_id = ? AND saled_at >= ? AND saled_at < ?`,
    [userId, startOfMonth, endOfMonth]
  );

  let revenue = 0;
  let profit = 0;
  let totalUnitsSold = 0;

  rows.forEach(row => {
    revenue += row.price * row.sold_quantity;
    profit += (row.price - row.buy_price) * row.sold_quantity;
    totalUnitsSold += row.sold_quantity;
  });

  return {
    revenue,
    profit,
    salesCount: rows.length,
    totalProductsSold: totalUnitsSold,
  };
}
async function getMostSoldProducts(userId, month) {
  if (!userId) throw new Error("User not authenticated");

  const year = new Date().getFullYear();
  const startOfMonth = new Date(year, month - 1, 1); // months 0-indexed
  const endOfMonth = new Date(year, month, 1);        // first day of next month

  // SQL query: aggregate sales per product and pick latest created/saled date
  const sql = `
    SELECT 
    sp.product_id AS id,
    ANY_VALUE(sp.name) AS name,
    ANY_VALUE(sp.price) AS price,
    ANY_VALUE(sp.buy_price) AS buyPrice,
    SUM(sp.quantity) AS quantity,
    SUM(sp.sold_quantity) AS soldQuantity,
    ANY_VALUE(sp.is_saled) AS isSaled,
    sp.category_id AS categoryId,
    ANY_VALUE(c.name) AS type,
    MAX(sp.created_at) AS createdAt,
    MAX(sp.saled_at) AS saledAt
FROM sold_products sp
JOIN categories c ON c.id = sp.category_id
WHERE sp.user_id = ? 
  AND sp.saled_at >= ? 
  AND sp.saled_at < ?
GROUP BY sp.product_id, sp.category_id
ORDER BY soldQuantity DESC
LIMIT 5;
`;

  const rows = await conn.query(sql, [userId, startOfMonth, endOfMonth]);

  // Map DB rows to JS objects
  return rows.map(row => ({
    id: row.id,
    name: row.name,
    price: parseFloat(row.price),
    buy_price: parseFloat(row.buyPrice),
    quantity: row.quantity,
    sold_quantity: parseInt(row.soldQuantity, 10),
    is_saled: row.isSaled === 1,
    category_id: row.categoryId,
    type: row.type,
    createdAt: row.createdAt,
    saledAt: row.saledAt,
  }));
}


async function getCategoryPerformance(userId, month) {
  if (!userId) throw new Error('User not authenticated');

  const now = new Date();
  const startOfMonth = new Date(now.getFullYear(), month - 1, 1);
  const endOfMonth =
    month === 12
      ? new Date(now.getFullYear() + 1, 0, 1)
      : new Date(now.getFullYear(), month, 1);

  const query = `
    SELECT sp.category_id, c.name AS categoryName,
           SUM(sp.sold_quantity) AS productsSold,
           SUM(sp.price * sp.sold_quantity) AS revenue,
           SUM((sp.price - sp.buy_price) * sp.sold_quantity) AS profit
    FROM sold_products sp
    JOIN categories c ON sp.category_id = c.id
    WHERE sp.user_id = ? AND sp.saled_at >= ? AND sp.saled_at < ?
    GROUP BY sp.category_id, c.name
  `;

  const rows = await conn.query(query, [userId, startOfMonth, endOfMonth]);

  // Convert result to a map with category names
  const performance = {};
  for (const row of rows) {
    performance[row.categoryName] = {
      categoryName: row.categoryName,
      productsSold: Number(row.productsSold) || 0,
      revenue: Number(row.revenue) || 0,
      profit: Number(row.profit) || 0,
    };
  }

  return performance;
}


module.exports = {
  addProduct,
  getProducts,
  updateProduct,
  deleteProduct,
  sellProduct,
  getSoldProducts,
  getDailyStats,
  getMonthlyStats,
  getMostSoldProducts,
  getCategoryPerformance,
  getProductById
};
