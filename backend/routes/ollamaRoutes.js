const express = require('express');
const router = express.Router();
const ollamaService = require('../services/ollamaService');

// POST /api/ollama/chat
router.post('/chat', async (req, res) => {
  const { sessionId, message } = req.body;
  try {
    const response = await ollamaService.chat(sessionId, message);
    res.json({ response });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;