// import express module
const express = require('express');
// call the router method 
const router = express.Router();
// import install route
const installRouter = require('./install.route');
// import auth route
const authRoute = require('./auth.route');
// import product route
const productRoute = require('./product.route');
// import category route
const categoryRoute = require('./category.route')
// use install route
router.use('/install', installRouter);
// use auth route
router.use('/api/auth', authRoute);
// use product route
router.use('/api/products', productRoute);
// use category route
router.use('/api/categories', categoryRoute);

module.exports = router;