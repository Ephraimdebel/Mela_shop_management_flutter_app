const productService = require('../services/product.service');

// Example: userId should come from auth middleware
async function addProduct(req, res) {
  try {
    const product = await productService.addProduct(req.body, req.user.userId);
    res.status(201).json(product);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function getProducts(req, res) {
  try {
    const products = await productService.getProducts(req.user.userId);
    res.json(products);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function updateProduct(req, res) {
  try {
    console.log("request body ", req.body)
    const product = await productService.updateProduct(req.body, req.user.userId);
    res.json(product);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function deleteProduct(req, res) {
  try {
    await productService.deleteProduct(req.params.id, req.user.userId);
    res.json({ success: true });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}
// get product by id
async function getProductById(req, res) {
  try {
    const product = await productService.getProductById(req.params.id, req.user.userId);
    res.json(product);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function sellProduct(req, res) {
  try {
    const { productId, quantitySold, sellingPrice } = req.body;
    await productService.sellProduct(productId, quantitySold, sellingPrice, req.user.userId);
    res.json({ success: true });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function getSoldProducts(req, res) {
  try {
    console.log("here in go sol product ", req.user.userId);
    const products = await productService.getSoldProducts(req.user.userId);
    console.log("products ", products)
    res.json(products);
  } catch (err) {
    console.log("Error fetching sold products:", err);
    res.status(400).json({ error: err.message });
  }
}


async function dailyStatsController(req, res) {
  try {
    const userId = req.user.userId; // assuming you attach user from JWT middleware
    const stats = await productService.getDailyStats(userId);
    res.json(stats);
  } catch (err) {
    console.error("Error fetching daily stats:", err);
    res.status(500).json({ message: "Failed to fetch daily stats" });
  }
}

async function monthlyStatsController(req, res) {
  try {
    const userId = req.user?.userId;
    const month = parseInt(req.query.month); // expects 1-12

    if (!userId) return res.status(401).json({ message: "Not authenticated" });
    if (!month || month < 1 || month > 12)
      return res.status(400).json({ message: "Invalid month" });

    const stats = await productService.getMonthlyStats(userId, month);
    return res.json(stats);
  } catch (err) {
    console.error("Error fetching monthly stats:", err);
    return res.status(500).json({ message: "Internal server error" });
  }
}

async function mostSoldProductsController(req, res) {
  try {
    const userId = req.user?.userId;
    const month = parseInt(req.query.month); // expects 1-12

    if (!userId) return res.status(401).json({ message: "Not authenticated" });
    if (!month || month < 1 || month > 12)
      return res.status(400).json({ message: "Invalid month" });

    const products = await productService.getMostSoldProducts(userId, month);
    return res.json(products);
  } catch (err) {
    console.error("Error fetching most sold products:", err);
    return res.status(500).json({ message: "Internal server error" });
  }
}

async function categoryPerformanceController(req, res) {
  try {
    const userId = req.user.userId; // assuming auth middleware sets req.user
    const month = parseInt(req.query.month, 10); // from query param

    if (!month || month < 1 || month > 12) {
      return res.status(400).json({ message: 'Invalid month' });
    }

    const stats = await productService.getCategoryPerformance(userId, month);
    return res.json(stats);
  } catch (err) {
    console.error('Error fetching category performance:', err);
    return res.status(500).json({ message: err.message });
  }
}
module.exports = {
  addProduct,
  getProducts,
  updateProduct,
  deleteProduct,
  sellProduct,
  getSoldProducts,
  // getDailySales,
  dailyStatsController,
  monthlyStatsController,
  mostSoldProductsController,
  categoryPerformanceController,
  getProductById
};
