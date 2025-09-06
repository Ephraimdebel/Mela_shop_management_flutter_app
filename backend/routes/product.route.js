const express = require('express');
const router = express.Router();
const productController = require('../controllers/product.controller');
const authMiddleware = require("../middlewares/auth.middleware");
router.post('/add', authMiddleware.verifyToken, productController.addProduct);
router.get('/',authMiddleware.verifyToken, productController.getProducts);

router.post('/sell', authMiddleware.verifyToken, productController.sellProduct);
router.get('/sold', authMiddleware.verifyToken, productController.getSoldProducts);
router.get('/daily', authMiddleware.verifyToken, productController.dailyStatsController);
router.get('/monthly', authMiddleware.verifyToken, productController.monthlyStatsController);
router.get('/most_sold', authMiddleware.verifyToken, productController.mostSoldProductsController);
router.get('/category_performance', authMiddleware.verifyToken, productController.categoryPerformanceController);

//

router.put('/update', authMiddleware.verifyToken, productController.updateProduct);
router.delete('/:id', authMiddleware.verifyToken, productController.deleteProduct);
router.get('/:id', authMiddleware.verifyToken, productController.getProductById);
module.exports = router;
