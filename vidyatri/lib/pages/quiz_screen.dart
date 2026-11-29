import 'package:flutter/material.dart';
import '../models/learning_models.dart';
import '../models/student.dart';
import '../services/app_data.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final String subjectName;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    required this.title,
    required this.subjectName,
    required this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _score = 0;
  QuizAttempt? _completedAttempt;

  void _selectOption(int index) {
    if (_answered) return;
    final question = widget.questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == question.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < widget.questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      final attempt = AppData.recordQuizAttempt(
        quizTitle: widget.title,
        subject: widget.subjectName,
        score: _score,
        totalQuestions: widget.questions.length,
      );
      setState(() {
        _completedAttempt = attempt;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final medium = AppData.student.medium;
    final isHindi = medium == 'Hindi';

    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Text(
            isHindi
                ? 'इस विषय के लिए कोई प्रश्न उपलब्ध नहीं है।'
                : 'No questions available for this quiz yet.',
          ),
        ),
      );
    }

    if (_completedAttempt != null) {
      final attempt = _completedAttempt!;
      final pct = (attempt.accuracy * 100).round();
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        size: 72,
                        color: AppColor.accentYellow,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isHindi ? 'क्विज़ पूर्ण!' : 'Quiz Complete!',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${attempt.score} / ${attempt.totalQuestions} ($pct%)',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primaryPurple,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Chip(
                            avatar: const Icon(
                              Icons.bolt,
                              color: AppColor.primaryPurple,
                            ),
                            label: Text('+${attempt.xpEarned} XP'),
                          ),
                          const SizedBox(width: 12),
                          Chip(
                            avatar: const Icon(
                              Icons.monetization_on,
                              color: AppColor.accentYellow,
                            ),
                            label: Text('+${attempt.coinsEarned} Coins'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primaryPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(isHindi ? 'वापस जाएँ' : 'Done'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final question = widget.questions[_currentIndex];
    final progress = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isHindi
                        ? 'प्रश्न ${_currentIndex + 1} / ${widget.questions.length}'
                        : 'Question ${_currentIndex + 1} of ${widget.questions.length}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${isHindi ? 'स्कोर' : 'Score'}: $_score',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColor.primaryPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: AppColor.primaryPurple,
                  backgroundColor:
                      AppColor.primaryPurple.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    question.question.get(medium),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView.builder(
                  itemCount: question.options.length,
                  itemBuilder: (context, idx) {
                    final option = question.options[idx];
                    Color? borderColor;
                    Color? bgColor;

                    if (_answered) {
                      if (idx == question.correctIndex) {
                        borderColor = AppColor.success;
                        bgColor = AppColor.success.withValues(alpha: 0.12);
                      } else if (idx == _selectedOption) {
                        borderColor = AppColor.error;
                        bgColor = AppColor.error.withValues(alpha: 0.12);
                      }
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: bgColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: borderColor ?? Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        title: Text(option.get(medium)),
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text(String.fromCharCode(65 + idx)),
                        ),
                        onTap: () => _selectOption(idx),
                      ),
                    );
                  },
                ),
              ),
              if (_answered) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.mint.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    question.explanation.get(medium),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _currentIndex + 1 < widget.questions.length
                          ? (isHindi ? 'अगला प्रश्न' : 'Next Question')
                          : (isHindi ? 'परिणाम देखें' : 'Finish Quiz'),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
