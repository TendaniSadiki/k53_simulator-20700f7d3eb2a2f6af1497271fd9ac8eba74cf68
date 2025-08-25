import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/app_styles.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _currentQuestion = 0;
  int _score = 0;
  // final FirestoreService _firestore = FirestoreService();

  // Sample K53 questions
  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'What does a red traffic light indicate?',
      'options': ['Stop', 'Proceed with caution', 'Speed up', 'Turn left'],
      'correctIndex': 0
    },
    {
      'question': 'When approaching a yield sign, you should:',
      'options': ['Stop completely', 'Slow down and be ready to stop', 'Speed up', 'Honk your horn'],
      'correctIndex': 1
    },
    {
      'question': 'What is the speed limit in a residential area?',
      'options': ['60 km/h', '80 km/h', '100 km/h', '120 km/h'],
      'correctIndex': 0
    }
  ];

  void _answerQuestion(int selectedIndex) {
    final isCorrect = selectedIndex == _questions[_currentQuestion]['correctIndex'];
    
    setState(() {
      if (isCorrect) _score++;
      _currentQuestion++;
    });

    // Save answer to Firestore
    // _firestore.saveAnswer(userId, {
    //   'question': _questions[_currentQuestion]['question'],
    //   'selectedOption': selectedIndex,
    //   'isCorrect': isCorrect,
    //   'timestamp': FieldValue.serverTimestamp()
    // });
  }

  void _shareResults() {
    Share.share(
      'I scored $_score out of ${_questions.length} on the K53 test!',
      subject: 'My K53 Test Results'
    );

    // Track share in Firestore
    // _firestore.trackShare(userId, sessionId);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentQuestion >= _questions.length) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Test Results',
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
                onPressed: _shareResults,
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
                  'Share Results on WhatsApp',
                  style: AppTextStyles.buttonMedium,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              ElevatedButton(
                onPressed: () => setState(() {
                  _currentQuestion = 0;
                  _score = 0;
                }),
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
                  'Restart Test',
                  style: AppTextStyles.buttonMedium,
                ),
              )
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentQuestion];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'K53 Test',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Question ${_currentQuestion + 1}/${_questions.length}',
              style: AppTextStyles.heading4.copyWith(color: AppColors.gray900),
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            Text(
              question['question'],
              style: AppTextStyles.heading3.copyWith(color: AppColors.gray900),
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            ...question['options'].asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXS),
                child: ElevatedButton(
                  onPressed: () => _answerQuestion(index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacingM,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.borderRadiusM,
                      ),
                    ),
                  ),
                  child: Text(
                    option,
                    style: AppTextStyles.buttonMedium,
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}