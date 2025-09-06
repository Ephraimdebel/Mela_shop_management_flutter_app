const authService = require('../services/auth.service');

async function signUp(req, res) {
  try {
    const user = await authService.signUp(req.body);
    console.log("user ", user);
    res.status(201).json(user);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function signIn(req, res) {
  // console.log("here in controller ")
  try {
    const data = await authService.signIn(req.body);
    // console.log("data ",data)
    res.status(200).json(data);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
}

async function getSignedInUser(req, res) {
  try {
    const user = await authService.getSignedInUser(req.user.userId);
    res.json(user);
  } catch (err) {
    res.status(404).json({ error: err.message });
  }
}

module.exports = { signUp, signIn, getSignedInUser };
