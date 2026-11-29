import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/learning_models.dart';
import '../services/api_service.dart';
import '../services/app_data.dart';
import '../services/curriculum_data.dart';
import 'quiz_screen.dart';

enum _TtsPlaybackState { stopped, playing, paused }

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final TextEditingController _questionController = TextEditingController();
  final List<_ChatMessage> _messages = [];

  // Voice Input (Speech-to-Text)
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isProcessingQuery = false;

  // Text-to-Speech (TTS)
  final FlutterTts _flutterTts = FlutterTts();
  _TtsPlaybackState _ttsState = _TtsPlaybackState.stopped;
  int? _activeSpeakingIndex;

  static const Color _navy = Color(0xFF10213C);
  static const Color _yellow = Color(0xFFFFB21A);
  static const Color _lavender = Color(0xFFEDE5FF);

  @override
  void initState() {
    super.initState();
    final isHi = AppData.student.medium == 'Hindi';
    _messages.add(
      _ChatMessage(
        isUser: false,
        text: isHi
            ? 'नमस्ते ${AppData.student.name}! मैं विद्यात्री AI ट्यूटर हूँ। गणित, विज्ञान, अंग्रेज़ी या कंप्यूटर से जुड़ा कोई भी प्रश्न पूछें या माइक से बोलें।'
            : 'Hi ${AppData.student.name}! I am VidyaTri AI Tutor. Ask any doubt in Math, Science, English, or Computer Science by typing or tapping the microphone.',
      ),
    );
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setSpeechRate(0.48);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() => _ttsState = _TtsPlaybackState.playing);
        }
      });
      _flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            _ttsState = _TtsPlaybackState.stopped;
            _activeSpeakingIndex = null;
          });
        }
      });
      _flutterTts.setCancelHandler(() {
        if (mounted) {
          setState(() {
            _ttsState = _TtsPlaybackState.stopped;
            _activeSpeakingIndex = null;
          });
        }
      });
      _flutterTts.setPauseHandler(() {
        if (mounted) {
          setState(() => _ttsState = _TtsPlaybackState.paused);
        }
      });
      _flutterTts.setContinueHandler(() {
        if (mounted) {
          setState(() => _ttsState = _TtsPlaybackState.playing);
        }
      });
      _flutterTts.setErrorHandler((msg) {
        if (mounted) {
          setState(() {
            _ttsState = _TtsPlaybackState.stopped;
            _activeSpeakingIndex = null;
          });
        }
      });
    } catch (_) {
      // Safe fallback in headless test environments
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    try {
      _speech.stop();
      _flutterTts.stop();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _toggleListening() async {
    final isHi = AppData.student.medium == 'Hindi';

    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    // Interrupt any active TTS before listening
    await _stopSpeaking();

    try {
      if (!_speechAvailable) {
        _speechAvailable = await _speech.initialize(
          onStatus: (status) {
            if (!mounted) return;
            if (status == 'done' || status == 'notListening') {
              setState(() => _isListening = false);
            }
          },
          onError: (error) {
            if (!mounted) return;
            setState(() => _isListening = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isHi
                      ? 'आवाज़ पहचानने में समस्या: ${error.errorMsg}'
                      : 'Voice recognition error: ${error.errorMsg}',
                ),
              ),
            );
          },
        );
      }

      if (!_speechAvailable) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHi
                  ? 'माइक्रोफ़ोन अनुमति अस्वीकृत या इस डिवाइस पर उपलब्ध नहीं है।'
                  : 'Microphone permission denied or speech recognition unavailable on this device.',
            ),
          ),
        );
        return;
      }

      final localeId = isHi ? 'hi_IN' : 'en_IN';
      setState(() => _isListening = true);

      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          listenMode: stt.ListenMode.dictation,
          partialResults: true,
        ),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _questionController.text = result.recognizedWords;
            _questionController.selection = TextSelection.fromPosition(
              TextPosition(offset: _questionController.text.length),
            );
            if (result.finalResult) {
              _isListening = false;
            }
          });
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isListening = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start voice input: $e')),
      );
    }
  }

  Future<void> _speakMessage(int index, String text) async {
    final isHi = AppData.student.medium == 'Hindi';
    try {
      if (_activeSpeakingIndex == index &&
          _ttsState == _TtsPlaybackState.playing) {
        await _flutterTts.pause();
        setState(() => _ttsState = _TtsPlaybackState.paused);
        return;
      }

      // Stop any previous playback to prevent overlap
      await _flutterTts.stop();

      final targetLang = isHi ? 'hi-IN' : 'en-IN';
      final isLangSupported = await _flutterTts.isLanguageAvailable(targetLang);
      if (isLangSupported == true) {
        await _flutterTts.setLanguage(targetLang);
      } else {
        await _flutterTts.setLanguage('en-US');
        if (isHi && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Hindi TTS voice unavailable on this device; using default voice.',
              ),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }

      setState(() {
        _activeSpeakingIndex = index;
        _ttsState = _TtsPlaybackState.playing;
      });
      await _flutterTts.speak(text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ttsState = _TtsPlaybackState.stopped;
        _activeSpeakingIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Text-to-Speech unavailable: $e')),
      );
    }
  }

  Future<void> _stopSpeaking() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _ttsState = _TtsPlaybackState.stopped;
        _activeSpeakingIndex = null;
      });
    }
  }

  Future<void> _askDoubt() async {
    final query = _questionController.text.trim();
    if (query.isEmpty || _isProcessingQuery) return;
    _questionController.clear();

    if (_isListening) {
      await _speech.stop();
    }

    setState(() {
      _isListening = false;
      _isProcessingQuery = true;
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
    if (apiReply != null && apiReply['response_text'] != null) {
      reply = apiReply['response_text'] as String;
    } else {
      reply = _generateTutorReply(query, AppData.student.medium);
    }

    if (!mounted) return;
    setState(() {
      _isProcessingQuery = false;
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
        : 'Great question! Break it down in 3 steps: (1) Identify the core concept, (2) Test with a simple example, and (3) Verify with a quick practice quiz using the button above.';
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
      backgroundColor: const Color(0xFFF7F8FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _navy,
        elevation: 0,
        title: Text(
          isHi ? 'विद्यात्री AI ट्यूटर' : 'VidyaTri AI Tutor',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: _generatePracticeQuiz,
            icon: const Icon(Icons.auto_awesome, size: 18, color: _navy),
            label: Text(
              isHi ? 'क्विज़ बनाएं' : 'Practice Quiz',
              style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isListening)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: _lavender,
                child: Row(
                  children: [
                    const Icon(Icons.mic, color: _navy, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      isHi
                          ? 'सुन रहा हूँ (${AppData.student.medium})... बोलना बंद करने पर भेजें।'
                          : 'Listening (${AppData.student.medium})... Tap mic again to stop or edit text.',
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isProcessingQuery ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isProcessingQuery && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _yellow,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('Thinking...'),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = _messages[index];
                  final isSpeakingThis = _activeSpeakingIndex == index &&
                      _ttsState == _TtsPlaybackState.playing;
                  final isPausedThis = _activeSpeakingIndex == index &&
                      _ttsState == _TtsPlaybackState.paused;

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
                        color: msg.isUser ? _navy : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: msg.isUser
                            ? null
                            : Border.all(color: const Color(0xFFE3E6F2)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.text,
                            style: TextStyle(
                              color: msg.isUser ? Colors.white : _navy,
                              height: 1.45,
                            ),
                          ),
                          if (!msg.isUser) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => _speakMessage(index, msg.text),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _lavender,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isSpeakingThis
                                              ? Icons.pause_rounded
                                              : Icons.volume_up_rounded,
                                          size: 16,
                                          color: _navy,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isSpeakingThis
                                              ? 'Pause'
                                              : (isPausedThis ? 'Resume' : 'Listen'),
                                          style: const TextStyle(
                                            color: _navy,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isSpeakingThis || isPausedThis) ...[
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: _stopSpeaking,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF4D9),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.stop_rounded,
                                              size: 16, color: _navy),
                                          SizedBox(width: 2),
                                          Text(
                                            'Stop',
                                            style: TextStyle(
                                              color: _navy,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  IconButton.filled(
                    tooltip: isHi ? 'आवाज़ से पूछें' : 'Voice Input',
                    onPressed: _toggleListening,
                    style: IconButton.styleFrom(
                      backgroundColor: _isListening ? _yellow : _lavender,
                      foregroundColor: _navy,
                    ),
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _questionController,
                      onSubmitted: (_) => _askDoubt(),
                      decoration: InputDecoration(
                        hintText: isHi
                            ? 'अपना प्रश्न पूछें (जैसे: photosynthesis, fraction)...'
                            : 'Ask a doubt (e.g. photosynthesis, fraction)...',
                        filled: true,
                        fillColor: const Color(0xFFF7F8FF),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFFD9DCE8)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isProcessingQuery ? null : _askDoubt,
                    style: IconButton.styleFrom(
                      backgroundColor: _yellow,
                      foregroundColor: _navy,
                    ),
                    icon: const Icon(Icons.send_rounded),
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
