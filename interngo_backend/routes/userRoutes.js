const express = require("express");

const router = express.Router();

const {
  getUsers,
  getSingleUser,
  addUser,
  updateUser,
  deleteUser,
} = require("../controllers/userController");

router.get("/users", getUsers);

router.get("/users/:id", getSingleUser);

router.post("/users", addUser);

router.put("/users/:id", updateUser);

router.delete("/users/:id", deleteUser);

module.exports = router;