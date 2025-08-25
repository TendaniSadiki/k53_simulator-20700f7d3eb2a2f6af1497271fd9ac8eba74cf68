const supabase = require('../supabaseClient');

// Create a new session with timestamp
async function createSession(sessionId) {
  try {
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
      console.error('Error creating session:', error);
      throw error;
    }
    
    return sessionId;
  } catch (error) {
    console.error('Error creating session:', error);
    throw error;
  }
}

// Add message to session history
async function addToSessionHistory(sessionId, message, response) {
  try {
    const newEntry = {
      timestamp: new Date().toISOString(),
      message,
      response
    };

    // First get the current history
    const { data: sessionData, error: fetchError } = await supabase
      .from('sessions')
      .select('history')
      .eq('id', sessionId)
      .single();

    if (fetchError) {
      console.error('Error fetching session:', fetchError);
      throw fetchError;
    }

    // Update the history array
    const updatedHistory = [...(sessionData.history || []), newEntry];
    
    const { error: updateError } = await supabase
      .from('sessions')
      .update({ history: updatedHistory })
      .eq('id', sessionId);

    if (updateError) {
      console.error('Error updating session history:', updateError);
      throw updateError;
    }
  } catch (error) {
    console.error('Error updating session history:', error);
    throw error;
  }
}

// End session and return history
async function endSession(sessionId) {
  try {
    // First get the session history
    const { data: sessionData, error: fetchError } = await supabase
      .from('sessions')
      .select('history')
      .eq('id', sessionId)
      .single();

    if (fetchError || !sessionData) {
      throw new Error('Session not found');
    }

    const history = sessionData.history || [];
    
    // Delete the session
    const { error: deleteError } = await supabase
      .from('sessions')
      .delete()
      .eq('id', sessionId);

    if (deleteError) {
      console.error('Error deleting session:', deleteError);
      throw deleteError;
    }

    return history;
  } catch (error) {
    console.error('Error ending session:', error);
    throw error;
  }
}

module.exports = {
  createSession,
  addToSessionHistory,
  endSession
};