import json
from sqlalchemy.orm import Session
from app.models import (
    SchoolClass, Subject, Chapter, Lesson, KeyTakeaway,
    Quiz, Question, Badge, DailyMission, RewardItem
)

def seed_database(db: Session):
    # 1. Classes 1 to 12
    for class_num in range(1, 13):
        existing_class = db.query(SchoolClass).filter(SchoolClass.class_number == class_num).first()
        if not existing_class:
            c = SchoolClass(
                class_number=class_num,
                title_en=f"Class {class_num}",
                title_hi=f"कक्षा {class_num}"
            )
            db.add(c)
    db.commit()

    # 2. Subjects
    subjects_data = [
        {
            "slug": "math",
            "name_en": "Mathematics",
            "name_hi": "गणित",
            "description_en": "Numbers, algebra, geometry, and problem-solving",
            "description_hi": "संख्याएँ, बीजगणित, ज्यामिति और समस्या-समाधान",
            "icon": "calculate",
            "color_hex": "#6C63FF",
        },
        {
            "slug": "science",
            "name_en": "Science",
            "name_hi": "विज्ञान",
            "description_en": "Matter, living organisms, energy, and space",
            "description_hi": "पदार्थ, जीवित प्राणी, ऊर्जा और अंतरिक्ष",
            "icon": "science",
            "color_hex": "#4ECDC4",
        },
        {
            "slug": "english",
            "name_en": "English",
            "name_hi": "अंग्रेज़ी",
            "description_en": "Grammar, vocabulary, and reading comprehension",
            "description_hi": "व्याकरण, शब्दावली और पठन बोध",
            "icon": "menu_book",
            "color_hex": "#FFC857",
        },
        {
            "slug": "cs",
            "name_en": "Computer Science",
            "name_hi": "कंप्यूटर विज्ञान",
            "description_en": "Algorithms, logic, hardware, and digital literacy",
            "description_hi": "एल्गोरिदम, तर्क, हार्डवेयर और डिजिटल साक्षरता",
            "icon": "computer",
            "color_hex": "#52B788",
        },
    ]

    subject_map = {}
    for s_data in subjects_data:
        subj = db.query(Subject).filter(Subject.slug == s_data["slug"]).first()
        if not subj:
            subj = Subject(
                slug=s_data["slug"],
                name_en=s_data["name_en"],
                name_hi=s_data["name_hi"],
                description_en=s_data["description_en"],
                description_hi=s_data["description_hi"],
                icon=s_data["icon"],
                color_hex=s_data["color_hex"],
            )
            db.add(subj)
            db.commit()
            db.refresh(subj)
        subject_map[s_data["slug"]] = subj

    # 3. Chapters, Lessons, Questions
    chapters_data = [
        {
            "subject_slug": "math",
            "slug": "math_ch1",
            "chapter_number": 1,
            "title_en": "Number Systems & Place Value",
            "title_hi": "संख्या प्रणाली और स्थानीय मान",
            "summary_en": "Understand whole numbers, place value, and mental arithmetic.",
            "summary_hi": "पूर्ण संख्याओं, स्थानीय मान और मानसिक गणित को समझें।",
            "estimated_minutes": 8,
            "xp_reward": 25,
            "coins_reward": 10,
            "sections": [
                {
                    "section_number": 1,
                    "heading_en": "What is Place Value?",
                    "heading_hi": "स्थानीय मान क्या है?",
                    "body_en": "Every digit in a number has a value determined by its position: Ones, Tens, Hundreds, Thousands, and beyond.",
                    "body_hi": "किसी संख्या में प्रत्येक अंक का मान उसके स्थान से तय होता है: इकाई, दहाई, सैकड़ा, हज़ार और आगे।",
                    "example_en": "Example: In 4,582 -> 4 is 4000, 5 is 500, 8 is 80, and 2 is 2.",
                    "example_hi": "उदाहरण: 4,582 में -> 4 का मान 4000, 5 का 500, 8 का 80 और 2 का 2 है।",
                },
                {
                    "section_number": 2,
                    "heading_en": "Even, Odd & Prime Numbers",
                    "heading_hi": "सम, विषम और अभाज्य संख्याएँ",
                    "body_en": "Even numbers are divisible by 2. Prime numbers have exactly two factors: 1 and themselves (like 2, 3, 5, 7, 11).",
                    "body_hi": "सम संख्याएँ 2 से विभाज्य होती हैं। अभाज्य संख्याओं के केवल दो गुणनखंड होते हैं: 1 और स्वयं संख्या (जैसे 2, 3, 5, 7, 11)।",
                    "example_en": "Example: 2 is the smallest prime number and the only even prime.",
                    "example_hi": "उदाहरण: 2 सबसे छोटी और एकमात्र सम अभाज्य संख्या है।",
                }
            ],
            "key_takeaways": [
                {"en": "Place value scales by powers of 10.", "hi": "स्थानीय मान 10 की घात के अनुसार बढ़ता है।"},
                {"en": "2 is the smallest and only even prime number.", "hi": "2 सबसे छोटी और एकमात्र सम अभाज्य संख्या है।"}
            ],
            "questions": [
                {
                    "question_en": "What is the place value of 7 in 3,742?",
                    "question_hi": "3,742 में 7 का स्थानीय मान क्या है?",
                    "options_en": ["7", "70", "700", "7000"],
                    "options_hi": ["7", "70", "700", "7000"],
                    "correct_index": 2,
                    "explanation_en": "7 is in the hundreds place, so its value is 7 x 100 = 700.",
                    "explanation_hi": "7 सैकड़े के स्थान पर है, इसलिए इसका मान 7 x 100 = 700 है।",
                },
                {
                    "question_en": "Which of the following is the only even prime number?",
                    "question_hi": "निम्नलिखित में से कौन एकमात्र सम अभाज्य संख्या है?",
                    "options_en": ["0", "2", "4", "6"],
                    "options_hi": ["0", "2", "4", "6"],
                    "correct_index": 1,
                    "explanation_en": "2 has only two factors (1 and 2) and is divisible by 2.",
                    "explanation_hi": "2 के केवल दो गुणनखंड (1 और 2) हैं और यह 2 से विभाज्य है।",
                }
            ]
        },
        {
            "subject_slug": "math",
            "slug": "math_ch2",
            "chapter_number": 2,
            "title_en": "Fractions, Ratios & Percentages",
            "title_hi": "भिन्न, अनुपात और प्रतिशत",
            "summary_en": "Master parts of a whole and real-world percentage calculations.",
            "summary_hi": "पूर्ण के भागों और वास्तविक जीवन के प्रतिशत की गणना सीखें।",
            "estimated_minutes": 10,
            "xp_reward": 30,
            "coins_reward": 12,
            "sections": [
                {
                    "section_number": 1,
                    "heading_en": "Understanding Fractions",
                    "heading_hi": "भिन्न को समझना",
                    "body_en": "A fraction represents equal parts of a whole. The top number is the numerator, and the bottom number is the denominator.",
                    "body_hi": "भिन्न किसी पूर्ण के बराबर भागों को दर्शाता है। ऊपर की संख्या अंश और नीचे की संख्या हर कहलाती है।",
                    "example_en": "Example: 1/2 = 50%, 1/4 = 25%, and 3/4 = 75%.",
                    "example_hi": "उदाहरण: 1/2 = 50%, 1/4 = 25%, और 3/4 = 75%।",
                }
            ],
            "key_takeaways": [
                {"en": "Percent means 'out of 100'.", "hi": "प्रतिशत का अर्थ '100 में से' होता है।"},
                {"en": "Multiply a fraction by 100 to convert it to a percentage.", "hi": "किसी भिन्न को प्रतिशत में बदलने के लिए 100 से गुणा करें।"}
            ],
            "questions": [
                {
                    "question_en": "What is 3/4 expressed as a percentage?",
                    "question_hi": "3/4 को प्रतिशत के रूप में क्या लिखा जाएगा?",
                    "options_en": ["25%", "50%", "75%", "80%"],
                    "options_hi": ["25%", "50%", "75%", "80%"],
                    "correct_index": 2,
                    "explanation_en": "(3 / 4) x 100 = 75%.",
                    "explanation_hi": "(3 / 4) x 100 = 75%।",
                }
            ]
        },
        {
            "subject_slug": "science",
            "slug": "sci_ch1",
            "chapter_number": 1,
            "title_en": "States of Matter",
            "title_hi": "पदार्थ की अवस्थाएँ",
            "summary_en": "Explore solids, liquids, gases, and how matter changes state.",
            "summary_hi": "ठोस, द्रव, गैस और अवस्था परिवर्तन को समझें।",
            "estimated_minutes": 7,
            "xp_reward": 25,
            "coins_reward": 10,
            "sections": [
                {
                    "section_number": 1,
                    "heading_en": "Three Fundamental States",
                    "heading_hi": "तीन मुख्य अवस्थाएँ",
                    "body_en": "Solids have fixed shape and volume. Liquids have fixed volume but take the shape of their container. Gases fill any available space.",
                    "body_hi": "ठोस का आकार और आयतन निश्चित होता है। द्रव का आयतन निश्चित होता है पर वे बर्तन का आकार ले लेते हैं। गैस उपलब्ध स्थान को भर देती है।",
                    "example_en": "Example: Water exists as ice (solid), water (liquid), and steam (gas).",
                    "example_hi": "उदाहरण: जल बर्फ (ठोस), पानी (द्रव) और भाप (गैस) के रूप में मिलता है।",
                }
            ],
            "key_takeaways": [
                {"en": "Heating causes melting; cooling causes freezing.", "hi": "गर्म करने पर गलन और ठंडा करने पर हिमीकरण होता है।"}
            ],
            "questions": [
                {
                    "question_en": "Which state of matter has a fixed volume but no fixed shape?",
                    "question_hi": "पदार्थ की किस अवस्था का आयतन निश्चित होता है लेकिन आकार निश्चित नहीं होता?",
                    "options_en": ["Solid", "Liquid", "Gas", "Plasma"],
                    "options_hi": ["ठोस", "द्रव", "गैस", "प्लाज़्मा"],
                    "correct_index": 1,
                    "explanation_en": "Liquids flow to take the shape of their container while keeping constant volume.",
                    "explanation_hi": "द्रव बहकर बर्तन का आकार ले लेते हैं जबकि उनका आयतन समान रहता है।",
                }
            ]
        },
        {
            "subject_slug": "english",
            "slug": "eng_ch1",
            "chapter_number": 1,
            "title_en": "Parts of Speech Essentials",
            "title_hi": "शब्द भेद की मूल बातें",
            "summary_en": "Identify nouns, verbs, adjectives, and adverbs in sentences.",
            "summary_hi": "वाक्यों में संज्ञा, क्रिया, विशेषण और क्रियाविशेषण की पहचान करें।",
            "estimated_minutes": 7,
            "xp_reward": 25,
            "coins_reward": 10,
            "sections": [
                {
                    "section_number": 1,
                    "heading_en": "Building Blocks of Sentences",
                    "heading_hi": "वाक्यों के मूल तत्व",
                    "body_en": "Nouns name people, places, or things. Verbs show actions. Adjectives describe nouns, and adverbs describe verbs.",
                    "body_hi": "संज्ञा व्यक्ति, स्थान या वस्तु का नाम बताती है। क्रिया कार्य दर्शाती है। विशेषण संज्ञा की विशेषता बताते हैं।",
                    "example_en": "Example: 'The clever student solved the puzzle quickly.'",
                    "example_hi": "उदाहरण: 'The clever student solved the puzzle quickly.'",
                }
            ],
            "key_takeaways": [
                {"en": "Every complete sentence needs a subject and a verb.", "hi": "प्रत्येक पूर्ण वाक्य में एक कर्ता और एक क्रिया होती है।"}
            ],
            "questions": [
                {
                    "question_en": "In 'She runs fast', what part of speech is 'runs'?",
                    "question_hi": "'She runs fast' में 'runs' क्या है?",
                    "options_en": ["Noun", "Verb", "Adjective", "Pronoun"],
                    "options_hi": ["संज्ञा (Noun)", "क्रिया (Verb)", "विशेषण (Adjective)", "सर्वनाम (Pronoun)"],
                    "correct_index": 1,
                    "explanation_en": "'Runs' describes an action, so it is a verb.",
                    "explanation_hi": "'Runs' एक कार्य को दर्शाता है, इसलिए यह एक क्रिया (Verb) है।",
                }
            ]
        },
        {
            "subject_slug": "cs",
            "slug": "cs_ch1",
            "chapter_number": 1,
            "title_en": "Algorithms & Binary Logic",
            "title_hi": "एल्गोरिदम और बाइनरी तर्क",
            "summary_en": "Understand step-by-step instructions and how computers count in 0s and 1s.",
            "summary_hi": "चरण-दर-चरण निर्देश और कंप्यूटर 0 व 1 में कैसे गिनती करते हैं, यह समझें।",
            "estimated_minutes": 8,
            "xp_reward": 30,
            "coins_reward": 12,
            "sections": [
                {
                    "section_number": 1,
                    "heading_en": "What is an Algorithm?",
                    "heading_hi": "एल्गोरिदम क्या है?",
                    "body_en": "An algorithm is a clear, step-by-step set of instructions used to solve a problem or complete a task.",
                    "body_hi": "एल्गोरिदम किसी समस्या को हल करने या कार्य को पूरा करने के लिए चरण-दर-चरण निर्देशों का एक समूह है।",
                    "example_en": "Example: Binary uses 0 and 1. Decimal 5 is 101 in binary.",
                    "example_hi": "उदाहरण: बाइनरी में 0 और 1 होते हैं। दशमलव 5 बाइनरी में 101 है।",
                }
            ],
            "key_takeaways": [
                {"en": "1 Byte = 8 Bits.", "hi": "1 बाइट = 8 बिट्स।"}
            ],
            "questions": [
                {
                    "question_en": "How many bits make 1 byte?",
                    "question_hi": "1 बाइट में कितने बिट्स होते हैं?",
                    "options_en": ["4 bits", "8 bits", "16 bits", "32 bits"],
                    "options_hi": ["4 बिट्स", "8 बिट्स", "16 बिट्स", "32 बिट्स"],
                    "correct_index": 1,
                    "explanation_en": "A standard byte consists of 8 bits.",
                    "explanation_hi": "एक मानक बाइट में 8 बिट्स होते हैं।",
                }
            ]
        }
    ]

    for c_data in chapters_data:
        subj = subject_map.get(c_data["subject_slug"])
        if not subj:
            continue
        chapter = db.query(Chapter).filter(Chapter.slug == c_data["slug"]).first()
        if not chapter:
            chapter = Chapter(
                slug=c_data["slug"],
                subject_id=subj.id,
                chapter_number=c_data["chapter_number"],
                title_en=c_data["title_en"],
                title_hi=c_data["title_hi"],
                summary_en=c_data["summary_en"],
                summary_hi=c_data["summary_hi"],
                estimated_minutes=c_data["estimated_minutes"],
                xp_reward=c_data["xp_reward"],
                coins_reward=c_data["coins_reward"],
            )
            db.add(chapter)
            db.commit()
            db.refresh(chapter)

            for sec in c_data["sections"]:
                lesson = Lesson(
                    chapter_id=chapter.id,
                    section_number=sec["section_number"],
                    heading_en=sec["heading_en"],
                    heading_hi=sec["heading_hi"],
                    body_en=sec["body_en"],
                    body_hi=sec["body_hi"],
                    example_en=sec.get("example_en"),
                    example_hi=sec.get("example_hi"),
                )
                db.add(lesson)

            for kt in c_data["key_takeaways"]:
                k = KeyTakeaway(
                    chapter_id=chapter.id,
                    text_en=kt["en"],
                    text_hi=kt["hi"],
                )
                db.add(k)

            # Create default quiz for chapter
            quiz = Quiz(
                slug=f"quiz_{chapter.slug}",
                chapter_id=chapter.id,
                title_en=f"{chapter.title_en} Quiz",
                title_hi=f"{chapter.title_hi} क्विज़",
                subject_name=subj.name_en,
                category="chapter_quiz",
                total_questions=len(c_data["questions"]),
            )
            db.add(quiz)
            db.commit()
            db.refresh(quiz)

            for q_data in c_data["questions"]:
                q = Question(
                    quiz_id=quiz.id,
                    chapter_id=chapter.id,
                    question_en=q_data["question_en"],
                    question_hi=q_data["question_hi"],
                    options_en=json.dumps(q_data["options_en"]),
                    options_hi=json.dumps(q_data["options_hi"]),
                    correct_index=q_data["correct_index"],
                    explanation_en=q_data["explanation_en"],
                    explanation_hi=q_data["explanation_hi"],
                )
                db.add(q)
            db.commit()

    # 4. Badges
    badges_data = [
        {
            "slug": "first_lesson",
            "title_en": "First Step",
            "title_hi": "पहला कदम",
            "description_en": "Complete your first lesson",
            "description_hi": "अपना पहला पाठ पूरा करें",
            "icon": "menu_book",
            "color_hex": "#4ECDC4",
            "requirement_type": "chapters",
            "requirement_value": 1,
        },
        {
            "slug": "quiz_starter",
            "title_en": "Quiz Whiz",
            "title_hi": "क्विज़ चैंपियन",
            "description_en": "Complete your first quiz",
            "description_hi": "अपना पहला क्विज़ पूरा करें",
            "icon": "quiz",
            "color_hex": "#6C63FF",
            "requirement_type": "quizzes",
            "requirement_value": 1,
        },
        {
            "slug": "streak_7",
            "title_en": "7 Day Streak",
            "title_hi": "7 दिन की स्ट्रीक",
            "description_en": "Learn 7 days in a row",
            "description_hi": "लगातार 7 दिनों तक सीखें",
            "icon": "local_fire_department",
            "color_hex": "#FFC857",
            "requirement_type": "streak",
            "requirement_value": 7,
        },
        {
            "slug": "scholar_5",
            "title_en": "Rising Scholar",
            "title_hi": "उभरता विद्वान",
            "description_en": "Complete 5 chapters",
            "description_hi": "5 अध्याय पूरे करें",
            "icon": "school",
            "color_hex": "#52B788",
            "requirement_type": "chapters",
            "requirement_value": 5,
        },
    ]

    for b in badges_data:
        existing = db.query(Badge).filter(Badge.slug == b["slug"]).first()
        if not existing:
            badge = Badge(**b)
            db.add(badge)
    db.commit()

    # 5. Daily Missions
    missions_data = [
        {
            "slug": "mission_lesson",
            "title_en": "Read a lesson",
            "title_hi": "एक पाठ पढ़ें",
            "description_en": "Complete 1 learning lesson today",
            "description_hi": "आज 1 पाठ पूरा करें",
            "target_count": 1,
            "xp_reward": 15,
            "coins_reward": 5,
            "icon": "menu_book",
        },
        {
            "slug": "mission_quiz",
            "title_en": "Take a quiz",
            "title_hi": "एक क्विज़ खेलें",
            "description_en": "Complete 1 practice quiz",
            "description_hi": "1 अभ्यास क्विज़ पूरा करें",
            "target_count": 1,
            "xp_reward": 30,
            "coins_reward": 10,
            "icon": "quiz",
        },
    ]

    for m in missions_data:
        existing = db.query(DailyMission).filter(DailyMission.slug == m["slug"]).first()
        if not existing:
            mission = DailyMission(**m)
            db.add(mission)
    db.commit()

    # 6. Reward Items
    rewards_data = [
        {
            "slug": "reward_star_frame",
            "title_en": "Golden Scholar Badge",
            "title_hi": "स्वर्ण विद्वान बैज",
            "description_en": "Unlock a special golden profile emblem",
            "description_hi": "विशेष स्वर्ण प्रोफ़ाइल प्रतीक अनलॉक करें",
            "cost_coins": 20,
            "icon": "workspace_premium",
            "color_hex": "#FFC857",
        },
        {
            "slug": "reward_cert",
            "title_en": "Merit Certificate",
            "title_hi": "योग्यता प्रमाणपत्र",
            "description_en": "Unlock offline merit certificate preview",
            "description_hi": "ऑफ़लाइन योग्यता प्रमाणपत्र अनलॉक करें",
            "cost_coins": 50,
            "icon": "card_membership",
            "color_hex": "#6C63FF",
        },
    ]

    for r in rewards_data:
        existing = db.query(RewardItem).filter(RewardItem.slug == r["slug"]).first()
        if not existing:
            reward = RewardItem(**r)
            db.add(reward)
    db.commit()
