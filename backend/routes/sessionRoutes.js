const express = require('express');
const router = express.Router();
const supabase = require('../supabaseClient');

// POST /api/sessions - Create a new session
router.post('/', async (req, res) => {
  try {
    const sessionId = require('crypto').randomUUID();
    const { data, error } = await supabase
      .from('sessions')
      .insert({
        id: sessionId,
        created_at: new Date().toISOString(),
        history: []
      })
      .select()
      .single();

    if (error) {
      console.error('Session creation error:', error);
      return res.status(500).json({ error: 'Failed to create session' });
    }

    res.status(201).json({ sessionId: data.id });
  } catch (error) {
    console.error('Session creation error:', error);
    res.status(500).json({ error: 'Failed to create session' });
  }
});

// DELETE /api/sessions/:sessionId - End a session and return history
router.delete('/:sessionId', async (req, res) => {
  try {
    const sessionId = req.params.sessionId;
    
    // First get the session history
    const { data: sessionData, error: fetchError } = await supabase
      .from('sessions')
      .select('history')
      .eq('id', sessionId)
      .single();

    if (fetchError || !sessionData) {
      return res.status(404).json({ error: 'Session not found' });
    }

    const history = sessionData.history || [];
    
    // Delete the session
    const { error: deleteError } = await supabase
      .from('sessions')
      .delete()
      .eq('id', sessionId);

    if (deleteError) {
      console.error('Session deletion error:', deleteError);
      return res.status(500).json({ error: 'Failed to end session' });
    }

    res.json({ history });
  } catch (error) {
    console.error('Session deletion error:', error);
    res.status(500).json({ error: 'Failed to end session' });
  }
});

module.exports = router;