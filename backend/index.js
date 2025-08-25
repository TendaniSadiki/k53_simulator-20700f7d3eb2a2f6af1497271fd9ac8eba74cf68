const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const ollamaRoutes = require('./routes/ollamaRoutes');
const sessionRoutes = require('./routes/sessionRoutes');

dotenv.config();

const app = express();
const PORT = process.env.PORT || 49425;

app.use(cors());
app.use(express.json());

// API Routes
app.use('/api/ollama', ollamaRoutes);
app.use('/api/sessions', sessionRoutes);

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok' });
});

const supabase = require('./supabaseClient');

// Session expiration job
const deleteOldSessions = async () => {
  const cutoff = new Date(Date.now() - 24 * 60 * 60 * 1000); // 24 hours
  try {
    const { data: oldSessions, error } = await supabase
      .from('sessions')
      .select('id')
      .lt('created_at', cutoff.toISOString());

    if (error) {
      console.error('Error fetching old sessions:', error);
      return;
    }

    const deletePromises = oldSessions.map(session =>
      supabase
        .from('sessions')
        .delete()
        .eq('id', session.id)
    );

    await Promise.all(deletePromises);
    console.log(`Cleaned up ${oldSessions.length} old sessions`);
  } catch (error) {
    console.error('Error cleaning up old sessions:', error);
  }
};

// Run daily
setInterval(deleteOldSessions, 24 * 60 * 60 * 1000);

// Run immediately on startup
deleteOldSessions();

app.listen(PORT, '0.0.0.0', () => {
  console.log(`AI backend running on port ${PORT}`);
});