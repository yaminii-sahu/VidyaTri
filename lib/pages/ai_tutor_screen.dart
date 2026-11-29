import 'package:flutter/material.dart';
import '../models/learning_models.dart';
import '../services/api_service.dart';
import '../services/app_data.dart';
import '../services/curriculum_data.dart';
import '../theme/app_theme.dart';
import 'quiz_screen.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final TextEditingController _questionController = TextEditingController();
  final List<_ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    final isHi = AppData.student.medium == 'Hindi';
    _messages.add(
      _ChatMessage(
        isUser: false,
        text: isHi
            ? 'नमस्ते ${AppData.student.name}! मैं विद्यात्री AI ट्यूटर हूँ। गणित, विज्ञान, अंग्रेज़ी या कंप्यूटर से जुड़ा कोई भी प्रश्न पूछें या अभ्यास क्विज़ बनाएं।'
            : 'Hi ${AppData.student.name}! I am VidyaTri AI Tutor. Ask any doubt in Math, Science, English, or Computer Science, or tap "Generate Practice Quiz" below.',
      ),
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _askDoubt() async {
    final query = _questionController.text.trim();
    if (query.isEmpty) return;
    _questionController.clear();

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: query));
    });

    // Try backend AI Tutor first if authenticated/reachable
    String? reply;
    final lang = AppData.student.medium == 'Hindi' ? 'hi' : 'en';
    final apiReply = await ApiService.askAiTutor(
      question: query,
      classNumber: AppData.student.studentClass,
      language: lang,
    );
    if (apiReply != null && apiReply['answer'] != null) {
      reply = apiReply['answer'] as String;
    } else {
      reply = _generateTutorReply(query, AppData.student.medium);
    }

    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(isUser: false, text: reply!));
    });
  }

  String _generateTutorReply(String query, String medium) {
    final q = query.toLowerCase();
    final isHi = medium == 'Hindi';

    if (q.contains('place value') ||
        q.contains('स्थानीय मान') ||
        q.contains('prime') ||
        q.contains('अभाज्य')) {
      return isHi
          ? 'स्थानीय मान किसी अंक के स्थान पर निर्भर करता है (इकाई, दहाई, सैकड़ा)। अभाज्य संख्याओं के केवल 2 गुणनखंड (1 और स्वयं) होते हैं, जैसे 2, 3, 5, 7।'
          : 'Place value depends on a digit\'s position (Ones, Tens, Hundreds). Prime numbers have exactly two factors: 1 and themselves (2, 3, 5, 7, 11).';
    }
    if (q.contains('fraction') ||
        q.contains('percent') ||
        q.contains('भिन्न') ||
        q.contains('प्रतिशत')) {
      return isHi
          ? 'किसी भिन्न को प्रतिशत में बदलने के लिए 100 से गुणा करें। उदाहरण: 3/4 × 100 = 75%।'
          : 'To convert a fraction to a percentage, multiply by 100. Example: 3/4 × 100 = 75%.';
    }
    if (q.contains('matter') ||
        q.contains('solid') ||
        q.contains('liquid') ||
        q.contains('पदार्थ') ||
        q.contains('द्रव')) {
      return isHi
          ? 'पदार्थ की तीन मुख्य अवस्थाएँ हैं: ठोस (निश्चित आकार), द्रव (निश्चित आयतन, बहने वाला), और गैस (स्थान भरने वाला)।'
          : 'Matter has 3 main states: Solid (fixed shape & volume), Liquid (fixed volume, flows), and Gas (expands to fill container).';
    }
    if (q.contains('photosynthesis') ||
        q.contains('chlorophyll') ||
        q.contains('प्रकाश संश्लेषण')) {
      return isHi
          ? 'प्रकाश संश्लेषण वह प्रक्रिया है जिसमें हरे पौधे क्लोरोफिल और सूर्य के प्रकाश की सहायता से CO₂ और पानी से भोजन बनाते हैं और ऑक्सीजन छोड़ते हैं।'
          : 'Photosynthesis is how green plants use chlorophyll and sunlight to turn CO₂ and water into glucose and oxygen.';
    }
    if (q.contains('binary') ||
        q.contains('algorithm') ||
        q.contains('byte') ||
        q.contains('बाइनरी')) {
      return isHi
          ? 'एल्गोरिदम चरण-दर-चरण निर्देश हैं। कंप्यूटर 0 और 1 (बाइनरी) में काम करते हैं, और 1 बाइट = 8 बिट्स होते हैं।'
          : 'An algorithm is a step-by-step recipe to solve a problem. Computers use binary (0s and 1s), and 1 Byte = 8 Bits.';
    }

    return isHi
        ? 'बहुत अच्छा प्रश्न! इसे छोटे भागों में समझें: मुख्य अवधारणा की पहचान करें, एक उदाहरण लिखें, और फिर अभ्यास क्विज़ से जांचें। आप नीचे "अभ्यास क्विज़ बनाएं" भी दबा सकते हैं!'
        : 'Great question! Break it down in 3 steps: (1) Identify the core concept, (2) Test with a simple example, and (3) Verify with a quick practice quiz using the button below.';
  }

  void _generatePracticeQuiz() {
    final questions = List<QuizQuestion>.from(CurriculumData.getAllQuestions())
      ..shuffle();
    final picked = questions.take(4).toList();
    final isHi = AppData.student.medium == 'Hindi';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          title: isHi ? 'AI अभ्यास क्विज़' : 'AI Practice Quiz',
          subjectName: isHi ? 'मिश्रित अभ्यास' : 'AI Mixed Practice',
          questions: picked,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = AppData.student.medium == 'Hindi';

    return Scaffold(
      appBar: AppBar(
        title: Text(isHi ? 'विद्यात्री AI ट्यूटर' : 'VidyaTri AI Tutor'),
        actions: [
          TextButton.icon(
            onPressed: _generatePracticeQuiz,
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: Text(isHi ? 'क्विज़ बनाएं' : 'Practice Quiz'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return Align(
                    alignment: msg.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? AppColor.primaryPurple
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isUser ? Colors.white : null,
                          height: 1.4,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _questionController,
                      onSubmitted: (_) => _askDoubt(),
                      decoration: InputDecoration(
                        hintText: isHi
                            ? 'अपना प्रश्न पूछें (जैसे: photosynthesis, fraction)...'
                            : 'Ask a doubt (e.g. photosynthesis, fraction)...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    onPressed: _askDoubt,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColor.primaryPurple,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final bool isUser;
  final String text;

  const _ChatMessage({required this.isUser, required this.text});
}
