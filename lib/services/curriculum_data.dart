import 'package:flutter/material.dart';
import '../models/learning_models.dart';
import '../theme/app_theme.dart';

class CurriculumData {
  static const List<SubjectInfo> subjects = [
    SubjectInfo(
      id: 'math',
      name: LocalizedText(en: 'Mathematics', hi: 'गणित'),
      description: LocalizedText(
        en: 'Numbers, algebra, geometry, and problem-solving',
        hi: 'संख्याएँ, बीजगणित, ज्यामिति और समस्या-समाधान',
      ),
      icon: Icons.calculate,
      color: AppColor.primaryPurple,
      chapters: [
        ChapterInfo(
          id: 'math_ch1',
          subjectId: 'math',
          chapterNumber: 1,
          minClass: 1,
          maxClass: 12,
          title: LocalizedText(
            en: 'Number Systems & Place Value',
            hi: 'संख्या प्रणाली और स्थानीय मान',
          ),
          summary: LocalizedText(
            en: 'Understand whole numbers, place value, and mental arithmetic.',
            hi: 'पूर्ण संख्याओं, स्थानीय मान और मानसिक गणित को समझें।',
          ),
          estimatedMinutes: 8,
          xpReward: 25,
          coinsReward: 10,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'What is Place Value?',
                hi: 'स्थानीय मान क्या है?',
              ),
              body: LocalizedText(
                en: 'Every digit in a number has a value determined by its position: Ones, Tens, Hundreds, Thousands, and beyond.',
                hi: 'किसी संख्या में प्रत्येक अंक का मान उसके स्थान से तय होता है: इकाई, दहाई, सैकड़ा, हज़ार और आगे।',
              ),
              example: LocalizedText(
                en: 'Example: In 4,582 → 4 is 4000, 5 is 500, 8 is 80, and 2 is 2.',
                hi: 'उदाहरण: 4,582 में → 4 का मान 4000, 5 का 500, 8 का 80 और 2 का 2 है।',
              ),
            ),
            LessonSection(
              heading: LocalizedText(
                en: 'Even, Odd & Prime Numbers',
                hi: 'सम, विषम और अभाज्य संख्याएँ',
              ),
              body: LocalizedText(
                en: 'Even numbers are divisible by 2. Prime numbers have exactly two factors: 1 and themselves (like 2, 3, 5, 7, 11).',
                hi: 'सम संख्याएँ 2 से विभाज्य होती हैं। अभाज्य संख्याओं के केवल दो गुणनखंड होते हैं: 1 और स्वयं संख्या (जैसे 2, 3, 5, 7, 11)।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Place value scales by powers of 10.',
              hi: 'स्थानीय मान 10 की घात के अनुसार बढ़ता है।',
            ),
            LocalizedText(
              en: '2 is the smallest and only even prime number.',
              hi: '2 सबसे छोटी और एकमात्र सम अभाज्य संख्या है।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'math_q1',
              subjectId: 'math',
              question: LocalizedText(
                en: 'What is the place value of 7 in 3,742?',
                hi: '3,742 में 7 का स्थानीय मान क्या है?',
              ),
              options: [
                LocalizedText(en: '7', hi: '7'),
                LocalizedText(en: '70', hi: '70'),
                LocalizedText(en: '700', hi: '700'),
                LocalizedText(en: '7000', hi: '7000'),
              ],
              correctIndex: 2,
              explanation: LocalizedText(
                en: '7 is in the hundreds place, so its value is 7 × 100 = 700.',
                hi: '7 सैकड़े के स्थान पर है, इसलिए इसका मान 7 × 100 = 700 है।',
              ),
            ),
            QuizQuestion(
              id: 'math_q2',
              subjectId: 'math',
              question: LocalizedText(
                en: 'Which of the following is the only even prime number?',
                hi: 'निम्नलिखित में से कौन एकमात्र सम अभाज्य संख्या है?',
              ),
              options: [
                LocalizedText(en: '0', hi: '0'),
                LocalizedText(en: '2', hi: '2'),
                LocalizedText(en: '4', hi: '4'),
                LocalizedText(en: '6', hi: '6'),
              ],
              correctIndex: 1,
              explanation: LocalizedText(
                en: '2 has only two factors (1 and 2) and is divisible by 2.',
                hi: '2 के केवल दो गुणनखंड (1 और 2) हैं और यह 2 से विभाज्य है।',
              ),
            ),
          ],
        ),
        ChapterInfo(
          id: 'math_ch2',
          subjectId: 'math',
          chapterNumber: 2,
          minClass: 4,
          maxClass: 12,
          title: LocalizedText(
            en: 'Fractions, Ratios & Percentages',
            hi: 'भिन्न, अनुपात और प्रतिशत',
          ),
          summary: LocalizedText(
            en: 'Master parts of a whole and real-world percentage calculations.',
            hi: 'पूर्ण के भागों और वास्तविक जीवन के प्रतिशत की गणना सीखें।',
          ),
          estimatedMinutes: 10,
          xpReward: 30,
          coinsReward: 12,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'Understanding Fractions',
                hi: 'भिन्न को समझना',
              ),
              body: LocalizedText(
                en: 'A fraction represents equal parts of a whole. The top number is the numerator, and the bottom number is the denominator.',
                hi: 'भिन्न किसी पूर्ण के बराबर भागों को दर्शाता है। ऊपर की संख्या अंश और नीचे की संख्या हर कहलाती है।',
              ),
              example: LocalizedText(
                en: 'Example: 1/2 = 50%, 1/4 = 25%, and 3/4 = 75%.',
                hi: 'उदाहरण: 1/2 = 50%, 1/4 = 25%, और 3/4 = 75%।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Percent means "out of 100".',
              hi: 'प्रतिशत का अर्थ "100 में से" होता है।',
            ),
            LocalizedText(
              en: 'Multiply a fraction by 100 to convert it to a percentage.',
              hi: 'किसी भिन्न को प्रतिशत में बदलने के लिए 100 से गुणा करें।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'math_q3',
              subjectId: 'math',
              question: LocalizedText(
                en: 'What is 3/4 expressed as a percentage?',
                hi: '3/4 को प्रतिशत के रूप में क्या लिखा जाएगा?',
              ),
              options: [
                LocalizedText(en: '25%', hi: '25%'),
                LocalizedText(en: '50%', hi: '50%'),
                LocalizedText(en: '75%', hi: '75%'),
                LocalizedText(en: '80%', hi: '80%'),
              ],
              correctIndex: 2,
              explanation: LocalizedText(
                en: '(3 / 4) × 100 = 75%.',
                hi: '(3 / 4) × 100 = 75%।',
              ),
            ),
          ],
        ),
        ChapterInfo(
          id: 'math_ch3',
          subjectId: 'math',
          chapterNumber: 3,
          minClass: 1,
          maxClass: 12,
          title: LocalizedText(
            en: 'Shapes, Perimeter & Area',
            hi: 'आकृतियाँ, परिमाप और क्षेत्रफल',
          ),
          summary: LocalizedText(
            en: 'Measure boundaries and surfaces of 2D geometric shapes.',
            hi: '2D ज्यामितीय आकृतियों की सीमा और सतह को मापना सीखें।',
          ),
          estimatedMinutes: 9,
          xpReward: 30,
          coinsReward: 12,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'Perimeter vs Area',
                hi: 'परिमाप बनाम क्षेत्रफल',
              ),
              body: LocalizedText(
                en: 'Perimeter is the total distance around a shape. Area is the space enclosed inside the shape.',
                hi: 'परिमाप किसी आकृति के चारों ओर की कुल दूरी है। क्षेत्रफल आकृति के अंदर घिरा हुआ स्थान है।',
              ),
              example: LocalizedText(
                en: 'Square of side 5 cm: Perimeter = 4 × 5 = 20 cm, Area = 5 × 5 = 25 sq cm.',
                hi: '5 सेमी भुजा वाला वर्ग: परिमाप = 4 × 5 = 20 सेमी, क्षेत्रफल = 5 × 5 = 25 वर्ग सेमी।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Rectangle Perimeter = 2 × (Length + Width).',
              hi: 'आयत का परिमाप = 2 × (लंबाई + चौड़ाई)।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'math_q4',
              subjectId: 'math',
              question: LocalizedText(
                en: 'What is the area of a square with side 6 cm?',
                hi: '6 सेमी भुजा वाले वर्ग का क्षेत्रफल क्या होगा?',
              ),
              options: [
                LocalizedText(en: '12 sq cm', hi: '12 वर्ग सेमी'),
                LocalizedText(en: '24 sq cm', hi: '24 वर्ग सेमी'),
                LocalizedText(en: '36 sq cm', hi: '36 वर्ग सेमी'),
                LocalizedText(en: '30 sq cm', hi: '30 वर्ग सेमी'),
              ],
              correctIndex: 2,
              explanation: LocalizedText(
                en: 'Area of a square = side × side = 6 × 6 = 36 sq cm.',
                hi: 'वर्ग का क्षेत्रफल = भुजा × भुजा = 6 × 6 = 36 वर्ग सेमी।',
              ),
            ),
          ],
        ),
      ],
    ),
    SubjectInfo(
      id: 'science',
      name: LocalizedText(en: 'Science', hi: 'विज्ञान'),
      description: LocalizedText(
        en: 'Matter, living organisms, energy, and space',
        hi: 'पदार्थ, जीवित प्राणी, ऊर्जा और अंतरिक्ष',
      ),
      icon: Icons.science,
      color: AppColor.mint,
      chapters: [
        ChapterInfo(
          id: 'sci_ch1',
          subjectId: 'science',
          chapterNumber: 1,
          title: LocalizedText(
            en: 'States of Matter',
            hi: 'पदार्थ की अवस्थाएँ',
          ),
          summary: LocalizedText(
            en: 'Explore solids, liquids, gases, and how matter changes state.',
            hi: 'ठोस, द्रव, गैस और अवस्था परिवर्तन को समझें।',
          ),
          estimatedMinutes: 7,
          xpReward: 25,
          coinsReward: 10,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'Three Fundamental States',
                hi: 'तीन मुख्य अवस्थाएँ',
              ),
              body: LocalizedText(
                en: 'Solids have fixed shape and volume. Liquids have fixed volume but take the shape of their container. Gases fill any available space.',
                hi: 'ठोस का आकार और आयतन निश्चित होता है। द्रव का आयतन निश्चित होता है पर वे बर्तन का आकार ले लेते हैं। गैस उपलब्ध स्थान को भर देती है।',
              ),
              example: LocalizedText(
                en: 'Water exists as ice (solid), water (liquid), and steam (gas).',
                hi: 'जल बर्फ (ठोस), पानी (द्रव) और भाप (गैस) के रूप में मिलता है।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Heating causes melting and evaporation; cooling causes condensation and freezing.',
              hi: 'गर्म करने पर गलन और वाष्पीकरण होता है; ठंडा करने पर संघनन और हिमीकरण होता है।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'sci_q1',
              subjectId: 'science',
              question: LocalizedText(
                en: 'Which state of matter has a fixed volume but no fixed shape?',
                hi: 'पदार्थ की किस अवस्था का आयतन निश्चित होता है लेकिन आकार निश्चित नहीं होता?',
              ),
              options: [
                LocalizedText(en: 'Solid', hi: 'ठोस'),
                LocalizedText(en: 'Liquid', hi: 'द्रव'),
                LocalizedText(en: 'Gas', hi: 'गैस'),
                LocalizedText(en: 'Plasma', hi: 'प्लाज़्मा'),
              ],
              correctIndex: 1,
              explanation: LocalizedText(
                en: 'Liquids flow to take the shape of their container while keeping constant volume.',
                hi: 'द्रव बहकर बर्तन का आकार ले लेते हैं जबकि उनका आयतन समान रहता है।',
              ),
            ),
          ],
        ),
        ChapterInfo(
          id: 'sci_ch2',
          subjectId: 'science',
          chapterNumber: 2,
          title: LocalizedText(
            en: 'Photosynthesis & Plant Life',
            hi: 'प्रकाश संश्लेषण और पादप जीवन',
          ),
          summary: LocalizedText(
            en: 'Learn how green plants make food using sunlight.',
            hi: 'जानें कि हरे पौधे सूर्य के प्रकाश से भोजन कैसे बनाते हैं।',
          ),
          estimatedMinutes: 8,
          xpReward: 30,
          coinsReward: 12,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'How Plants Make Food',
                hi: 'पौधे भोजन कैसे बनाते हैं',
              ),
              body: LocalizedText(
                en: 'Chlorophyll in green leaves captures sunlight to convert carbon dioxide and water into glucose and oxygen.',
                hi: 'हरी पत्तियों में क्लोरोफिल सूर्य के प्रकाश को ग्रहण करके कार्बन डाइऑक्साइड और पानी को ग्लूकोज और ऑक्सीजन में बदलता है।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Plants release oxygen during photosynthesis.',
              hi: 'प्रकाश संश्लेषण के दौरान पौधे ऑक्सीजन छोड़ते हैं।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'sci_q2',
              subjectId: 'science',
              question: LocalizedText(
                en: 'Which pigment gives leaves their green color and absorbs sunlight?',
                hi: 'कौन-सा वर्णक पत्तियों को हरा रंग देता है और सूर्य का प्रकाश सोखता है?',
              ),
              options: [
                LocalizedText(en: 'Hemoglobin', hi: 'हीमोग्लोबिन'),
                LocalizedText(en: 'Chlorophyll', hi: 'क्लोरोफिल'),
                LocalizedText(en: 'Melanin', hi: 'मेलानिन'),
                LocalizedText(en: 'Glucose', hi: 'ग्लूकोज'),
              ],
              correctIndex: 1,
              explanation: LocalizedText(
                en: 'Chlorophyll is the green pigment essential for photosynthesis.',
                hi: 'क्लोरोफिल प्रकाश संश्लेषण के लिए आवश्यक हरा वर्णक है।',
              ),
            ),
          ],
        ),
      ],
    ),
    SubjectInfo(
      id: 'english',
      name: LocalizedText(en: 'English', hi: 'अंग्रेज़ी'),
      description: LocalizedText(
        en: 'Grammar, vocabulary, and reading comprehension',
        hi: 'व्याकरण, शब्दावली और पठन बोध',
      ),
      icon: Icons.menu_book,
      color: AppColor.accentYellow,
      chapters: [
        ChapterInfo(
          id: 'eng_ch1',
          subjectId: 'english',
          chapterNumber: 1,
          title: LocalizedText(
            en: 'Parts of Speech Essentials',
            hi: 'शब्द भेद (Parts of Speech) की मूल बातें',
          ),
          summary: LocalizedText(
            en: 'Identify nouns, verbs, adjectives, and adverbs in sentences.',
            hi: 'वाक्यों में संज्ञा, क्रिया, विशेषण और क्रियाविशेषण की पहचान करें।',
          ),
          estimatedMinutes: 7,
          xpReward: 25,
          coinsReward: 10,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'Building Blocks of Sentences',
                hi: 'वाक्यों के मूल तत्व',
              ),
              body: LocalizedText(
                en: 'Nouns name people, places, or things. Verbs show actions. Adjectives describe nouns, and adverbs describe verbs.',
                hi: 'संज्ञा व्यक्ति, स्थान या वस्तु का नाम बताती है। क्रिया कार्य दर्शाती है। विशेषण संज्ञा की विशेषता बताते हैं।',
              ),
              example: LocalizedText(
                en: 'Example: "The clever student solved the puzzle quickly." (clever = adjective, solved = verb, quickly = adverb)',
                hi: 'उदाहरण: "The clever student solved the puzzle quickly."',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: 'Every complete sentence needs a subject and a verb.',
              hi: 'प्रत्येक पूर्ण वाक्य में एक कर्ता और एक क्रिया होती है।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'eng_q1',
              subjectId: 'english',
              question: LocalizedText(
                en: 'In "She runs fast", what part of speech is "runs"?',
                hi: '"She runs fast" में "runs" क्या है?',
              ),
              options: [
                LocalizedText(en: 'Noun', hi: 'संज्ञा (Noun)'),
                LocalizedText(en: 'Verb', hi: 'क्रिया (Verb)'),
                LocalizedText(en: 'Adjective', hi: 'विशेषण (Adjective)'),
                LocalizedText(en: 'Pronoun', hi: 'सर्वनाम (Pronoun)'),
              ],
              correctIndex: 1,
              explanation: LocalizedText(
                en: '"Runs" describes an action, so it is a verb.',
                hi: '"Runs" एक कार्य को दर्शाता है, इसलिए यह एक क्रिया (Verb) है।',
              ),
            ),
          ],
        ),
      ],
    ),
    SubjectInfo(
      id: 'cs',
      name: LocalizedText(en: 'Computer Science', hi: 'कंप्यूटर विज्ञान'),
      description: LocalizedText(
        en: 'Algorithms, logic, hardware, and digital literacy',
        hi: 'एल्गोरिदम, तर्क, हार्डवेयर और डिजिटल साक्षरता',
      ),
      icon: Icons.computer,
      color: AppColor.success,
      chapters: [
        ChapterInfo(
          id: 'cs_ch1',
          subjectId: 'cs',
          chapterNumber: 1,
          title: LocalizedText(
            en: 'Algorithms & Binary Logic',
            hi: 'एल्गोरिदम और बाइनरी तर्क',
          ),
          summary: LocalizedText(
            en: 'Understand step-by-step instructions and how computers count in 0s and 1s.',
            hi: 'चरण-दर-चरण निर्देश और कंप्यूटर 0 व 1 में कैसे गिनती करते हैं, यह समझें।',
          ),
          estimatedMinutes: 8,
          xpReward: 30,
          coinsReward: 12,
          sections: [
            LessonSection(
              heading: LocalizedText(
                en: 'What is an Algorithm?',
                hi: 'एल्गोरिदम क्या है?',
              ),
              body: LocalizedText(
                en: 'An algorithm is a clear, step-by-step set of instructions used to solve a problem or complete a task.',
                hi: 'एल्गोरिदम किसी समस्या को हल करने या कार्य को पूरा करने के लिए चरण-दर-चरण निर्देशों का एक स्पष्ट समूह है।',
              ),
              example: LocalizedText(
                en: 'Binary uses only 0 and 1. For example, decimal 5 is 101 in binary.',
                hi: 'बाइनरी में केवल 0 और 1 का उपयोग होता है। उदाहरण के लिए, दशमलव 5 बाइनरी में 101 है।',
              ),
            ),
          ],
          keyTakeaways: [
            LocalizedText(
              en: '1 Byte = 8 Bits.',
              hi: '1 बाइट = 8 बिट्स।',
            ),
          ],
          quizQuestions: [
            QuizQuestion(
              id: 'cs_q1',
              subjectId: 'cs',
              question: LocalizedText(
                en: 'How many bits make 1 byte?',
                hi: '1 बाइट में कितने बिट्स होते हैं?',
              ),
              options: [
                LocalizedText(en: '4 bits', hi: '4 बिट्स'),
                LocalizedText(en: '8 bits', hi: '8 बिट्स'),
                LocalizedText(en: '16 bits', hi: '16 बिट्स'),
                LocalizedText(en: '32 bits', hi: '32 बिट्स'),
              ],
              correctIndex: 1,
              explanation: LocalizedText(
                en: 'A standard byte consists of 8 bits.',
                hi: 'एक मानक बाइट में 8 बिट्स होते हैं।',
              ),
            ),
          ],
        ),
      ],
    ),
  ];

  static const List<BadgeInfo> allBadges = [
    BadgeInfo(
      id: 'first_lesson',
      title: LocalizedText(en: 'First Step', hi: 'पहला कदम'),
      description: LocalizedText(
        en: 'Complete your first lesson',
        hi: 'अपना पहला पाठ पूरा करें',
      ),
      icon: Icons.menu_book,
      color: AppColor.mint,
    ),
    BadgeInfo(
      id: 'quiz_starter',
      title: LocalizedText(en: 'Quiz Whiz', hi: 'क्विज़ चैंपियन'),
      description: LocalizedText(
        en: 'Complete your first quiz',
        hi: 'अपना पहला क्विज़ पूरा करें',
      ),
      icon: Icons.quiz,
      color: AppColor.primaryPurple,
    ),
    BadgeInfo(
      id: 'streak_7',
      title: LocalizedText(en: '7 Day Streak', hi: '7 दिन की स्ट्रीक'),
      description: LocalizedText(
        en: 'Learn 7 days in a row',
        hi: 'लगातार 7 दिनों तक सीखें',
      ),
      icon: Icons.local_fire_department,
      color: AppColor.accentYellow,
    ),
    BadgeInfo(
      id: 'scholar_5',
      title: LocalizedText(en: 'Rising Scholar', hi: 'उभरता विद्वान'),
      description: LocalizedText(
        en: 'Complete 5 chapters',
        hi: '5 अध्याय पूरे करें',
      ),
      icon: Icons.school,
      color: AppColor.success,
    ),
  ];

  static const List<DailyMission> dailyMissions = [
    DailyMission(
      id: 'mission_lesson',
      title: LocalizedText(en: 'Read a lesson', hi: 'एक पाठ पढ़ें'),
      description: LocalizedText(
        en: 'Complete 1 learning lesson today',
        hi: 'आज 1 पाठ पूरा करें',
      ),
      targetCount: 1,
      xpReward: 15,
      coinsReward: 5,
      icon: Icons.menu_book,
    ),
    DailyMission(
      id: 'mission_quiz',
      title: LocalizedText(en: 'Take a quiz', hi: 'एक क्विज़ खेलें'),
      description: LocalizedText(
        en: 'Complete 1 practice quiz',
        hi: '1 अभ्यास क्विज़ पूरा करें',
      ),
      targetCount: 1,
      xpReward: 30,
      coinsReward: 10,
      icon: Icons.quiz,
    ),
  ];

  static const List<RewardItem> rewardShop = [
    RewardItem(
      id: 'reward_star_frame',
      title: LocalizedText(en: 'Golden Scholar Badge', hi: 'स्वर्ण विद्वान बैज'),
      description: LocalizedText(
        en: 'Unlock a special golden profile emblem',
        hi: 'विशेष स्वर्ण प्रोफ़ाइल प्रतीक अनलॉक करें',
      ),
      costCoins: 20,
      icon: Icons.workspace_premium,
      color: AppColor.accentYellow,
    ),
    RewardItem(
      id: 'reward_cert',
      title: LocalizedText(
        en: 'Merit Certificate',
        hi: 'योग्यता प्रमाणपत्र',
      ),
      description: LocalizedText(
        en: 'Unlock offline merit certificate preview',
        hi: 'ऑफ़लाइन योग्यता प्रमाणपत्र अनलॉक करें',
      ),
      costCoins: 50,
      icon: Icons.card_membership,
      color: AppColor.primaryPurple,
    ),
  ];

  static List<QuizQuestion> getAllQuestions() {
    final questions = <QuizQuestion>[];
    for (final s in subjects) {
      for (final c in s.chapters) {
        questions.addAll(c.quizQuestions);
      }
    }
    return questions;
  }

  static SubjectInfo? findSubject(String id) {
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  static ChapterInfo? findChapter(String chapterId) {
    for (final s in subjects) {
      for (final c in s.chapters) {
        if (c.id == chapterId) return c;
      }
    }
    return null;
  }
}
