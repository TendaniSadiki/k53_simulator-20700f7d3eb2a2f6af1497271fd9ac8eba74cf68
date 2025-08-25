class OllamaService {
  async chat(sessionId, message) {
    try {
      const response = await fetch('http://localhost:11434/api/generate', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            model: 'deepseek-coder:1.3b',
            prompt: message,
            stream: false
        })
      });

      if (!response.ok) {
        throw new Error(`Ollama API error: ${response.status}`);
      }

      const data = await response.json();
      return data.response;
    } catch (error) {
      console.error('Ollama API error:', error);
      throw new Error('Failed to get AI response');
    }
  }
}

module.exports = new OllamaService();