import 'dart:async';
import 'package:flutter/material.dart';
import '../models/learning_models.dart';
import '../services/app_data.dart';
import '../theme/app_theme.dart';
import 'quiz_screen.dart';

class LessonScreen extends StatefulWidget {
  final SubjectInfo subject;
  final ChapterInfo chapter;

  const LessonScreen({
    super.key,
    required this.subject,
    required this.chapter,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isReadingAloud = false;
  int _activeSectionIndex = -1;
  double _speechSpeed = 1.0;
  Timer? _readTimer;

  void _toggleReadAloud() {
    if (_isReadingAloud) {
      _stopReadAloud();
      return;
    }
    setState(() {
      _isReadingAloud = true;
      _activeSectionIndex = 0;
    });
    _scheduleNextSection();
  }

  void _scheduleNextSection() {
    _readTimer?.cancel();
    final ms = (3200 / _speechSpeed).round();
    _readTimer = Timer(Duration(milliseconds: ms), () {
      if (!mounted || !_isReadingAloud) return;
      if (_activeSectionIndex + 1 < widget.chapter.sections.length) {
        setState(() {
          _activeSectionIndex++;
        });
        _scheduleNextSection();
      } else {
        _stopReadAloud();
      }
    });
  }

  void _stopReadAloud() {
    _readTimer?.cancel();
    if (mounted) {
      setState(() {
        _isReadingAloud = false;
        _activeSectionIndex = -1;
      });
    }
  }

  @override
  void dispose() {
    _readTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medium = AppData.student.medium;
    final isHindi = medium == 'Hindi';
    final isCompleted =
        AppData.student.completedLessonIds.contains(widget.chapter.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.title.get(medium)),
        actions: [
          IconButton(
            tooltip: isHindi ? 'सुनकर सीखें' : 'Read Aloud (Voice Guide)',
            icon: Icon(
              _isReadingAloud ? Icons.stop_circle : Icons.volume_up_rounded,
              color: _isReadingAloud ? AppColor.error : null,
            ),
            onPressed: _toggleReadAloud,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Voice-based learning bar
            Card(
              color: AppColor.primaryPurple.withValues(alpha: 0.1),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      _isReadingAloud
                          ? Icons.graphic_eq
                          : Icons.record_voice_over,
                      color: AppColor.primaryPurple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isReadingAloud
                            ? (isHindi
                                ? 'ऑडियो गाइड सक्रिय है...'
                                : 'Voice guide active (reading section ${_activeSectionIndex + 1})')
                            : (isHindi
                                ? 'आवाज़ के साथ पाठ सुनें'
                                : 'Voice-Guided Read Aloud'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DropdownButton<double>(
                      value: _speechSpeed,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 0.8, child: Text('0.8x')),
                        DropdownMenuItem(value: 1.0, child: Text('1.0x')),
                        DropdownMenuItem(value: 1.25, child: Text('1.25x')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _speechSpeed = v);
                        }
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        _isReadingAloud ? Icons.pause : Icons.play_arrow,
                        color: AppColor.primaryPurple,
                      ),
                      onPressed: _toggleReadAloud,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sections
            ...List.generate(widget.chapter.sections.length, (idx) {
              final section = widget.chapter.sections[idx];
              final isHighlighted = _isReadingAloud && _activeSectionIndex == idx;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: isHighlighted
                      ? Border.all(color: AppColor.primaryPurple, width: 2)
                      : null,
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.heading.get(medium),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColor.primaryPurple,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          section.body.get(medium),
                          style: const TextStyle(fontSize: 15, height: 1.55),
                        ),
                        if (section.example != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColor.mint.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              section.example!.get(medium),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Key Takeaways
            if (widget.chapter.keyTakeaways.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                isHindi ? 'मुख्य बिंदु' : 'Key Takeaways',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: widget.chapter.keyTakeaways.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              size: 20,
                              color: AppColor.accentYellow,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(item.get(medium))),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Complete Lesson Button
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isCompleted
                    ? null
                    : () {
                        final awarded = AppData.completeLesson(widget.chapter);
                        setState(() {});
                        if (awarded) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isHindi
                                    ? 'पाठ पूर्ण! +${widget.chapter.xpReward} XP और +${widget.chapter.coinsReward} सिक्के मिले!'
                                    : 'Lesson completed! +${widget.chapter.xpReward} XP & +${widget.chapter.coinsReward} Coins earned!',
                              ),
                            ),
                          );
                        }
                      },
                icon: Icon(
                  isCompleted ? Icons.check_circle : Icons.task_alt,
                ),
                label: Text(
                  isCompleted
                      ? (isHindi ? 'पाठ पूर्ण हो गया' : 'Lesson Completed')
                      : (isHindi
                          ? 'पाठ पूर्ण चिह्नित करें (+${widget.chapter.xpReward} XP)'
                          : 'Mark Lesson Complete (+${widget.chapter.xpReward} XP)'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            if (widget.chapter.quizQuestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          title: widget.chapter.title.get(medium),
                          subjectName: widget.subject.name.get(medium),
                          questions: widget.chapter.quizQuestions,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.quiz),
                  label: Text(
                    isHindi ? 'अध्याय क्विज़ दें' : 'Take Chapter Quiz',
                  ),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
