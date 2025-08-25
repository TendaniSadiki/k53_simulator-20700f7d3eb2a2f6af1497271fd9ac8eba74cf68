import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/share_service.dart';
import '../constants/app_styles.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final SupabaseService _supabase = SupabaseService();
  final ShareService _shareService = ShareService();
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  int _score = 0;
  bool _isLoading = true;
  bool _showResults = false;
  String _sessionId = '';
  List<Map<String, dynamic>> _quizAnswers = [];

  @override
  void initState() {
    super.initState();
    _generateSessionId();
    _loadQuestions();
  }

  void _generateSessionId() {
    setState(() {
      _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    });
  }

  Future<void> _loadQuestions() async {
    try {
      final response = await _supabase.client
          .from('k53_questions')
          .select()
          .order('id')
          .limit(10);

      if (response != null) {
        setState(() {
          _questions = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading questions: $e');
      setState(() => _isLoading = false);
    }
  }

  void _handleAnswerSelection(int index) {
    setState(() {
      _selectedAnswerIndex = index;
    });
  }

  void _nextQuestion() {
    if (_selectedAnswerIndex != null) {
      // Check if answer is correct
      final currentQuestion = _questions[_currentQuestionIndex];
      final correctAnswerIndex = currentQuestion['correct_answer'] as int;
      final isCorrect = _selectedAnswerIndex == correctAnswerIndex;
      
      if (isCorrect) {
        setState(() => _score++);
      }

      // Record the answer for session history
      _quizAnswers.add({
        'question': currentQuestion['question_text'],
        'selected_answer': _selectedAnswerIndex,
        'correct_answer': correctAnswerIndex,
        'is_correct': isCorrect,
        'options': currentQuestion['options'],
      });

      // Move to next question or show results
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedAnswerIndex = null;
        });
      } else {
        _saveQuizResults();
        setState(() => _showResults = true);
      }
    }
  }

  Future<void> _saveQuizResults() async {
    try {
      final user = _supabase.client.auth.currentUser;
      if (user == null) return;

      // Create session for the quiz with user_id
      await _supabase.createSession(_sessionId, user.id);
      
      // Save quiz results to session history
      final resultsMessage = 'Completed K53 Quiz with score: $_score/${_questions.length}';
      await _supabase.addToSessionHistory(
        _sessionId,
        'Quiz Completed',
        resultsMessage
      );
      
      // Save detailed answers to session history
      for (final answer in _quizAnswers) {
        final optionText = (answer['options'] as List)[answer['selected_answer'] as int];
        final message = 'Q: ${answer['question']} - A: $optionText (${answer['is_correct'] ? 'Correct' : 'Incorrect'})';
        await _supabase.addToSessionHistory(_sessionId, 'Quiz Answer', message);
      }
    } catch (e) {
      print('Error saving quiz results: $e');
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _selectedAnswerIndex = null;
      _score = 0;
      _showResults = false;
      _quizAnswers.clear();
    });
    _generateSessionId();
    _loadQuestions();
  }

  void _shareResults() {
    final resultsMessage = 'I scored $_score/${_questions.length} on the K53 Quiz!';
    _shareService.shareViaWhatsApp(_sessionId, resultsMessage);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'K53 Quiz',
            style: AppTextStyles.heading3.copyWith(color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_showResults) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Quiz Results',
            style: AppTextStyles.heading3.copyWith(color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Your Score: $_score/${_questions.length}',
                style: AppTextStyles.heading2.copyWith(color: AppColors.gray900),
              ),
              const SizedBox(height: AppDimensions.spacingXL),
              ElevatedButton(
                onPressed: _restartQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingXL,
                    vertical: AppDimensions.spacingM,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadiusM,
                    ),
                  ),
                ),
                child: Text(
                  'Restart Quiz',
                  style: AppTextStyles.buttonMedium,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              ElevatedButton(
                onPressed: _shareResults,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingXL,
                    vertical: AppDimensions.spacingM,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadiusM,
                    ),
                  ),
                ),
                child: Text(
                  'Share on WhatsApp',
                  style: AppTextStyles.buttonMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'K53 Quiz',
            style: AppTextStyles.heading3.copyWith(color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
        body: Center(
          child: Text(
            'No questions available. Please check your database.',
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.gray600),
          ),
        ),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final options = List<String>.from(currentQuestion['options'] as List);
    final questionNumber = _currentQuestionIndex + 1;
    final totalQuestions = _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Question $questionNumber/$totalQuestions',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentQuestion['question_text'] as String,
              style: AppTextStyles.heading4.copyWith(color: AppColors.gray900),
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            ...options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXS),
                child: ListTile(
                  title: Text(
                    option,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray700),
                  ),
                  leading: Radio<int>(
                    value: index,
                    groupValue: _selectedAnswerIndex,
                    onChanged: (value) => _handleAnswerSelection(value!),
                    activeColor: AppColors.primary,
                  ),
                  onTap: () => _handleAnswerSelection(index),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.borderRadiusS),
                  ),
                  tileColor: AppColors.gray100,
                ),
              );
            }).toList(),
            const Spacer(),
            ElevatedButton(
              onPressed: _selectedAnswerIndex != null ? _nextQuestion : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingXL,
                  vertical: AppDimensions.spacingM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.borderRadiusM,
                  ),
                ),
              ),
              child: Text(
                _currentQuestionIndex == _questions.length - 1
                    ? 'Finish Quiz'
                    : 'Next Question',
                style: AppTextStyles.buttonMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}