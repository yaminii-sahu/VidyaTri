class AppStrings {
  static String t(String key, String medium) {
    final isHi = medium == 'Hindi';
    return _strings[key]?[isHi ? 'hi' : 'en'] ?? _strings[key]?['en'] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'home': {'en': 'Home', 'hi': 'होम'},
    'learn': {'en': 'Learn', 'hi': 'सीखें'},
    'play': {'en': 'Play', 'hi': 'खेलें'},
    'rewards': {'en': 'Rewards', 'hi': 'पुरस्कार'},
    'profile': {'en': 'Profile', 'hi': 'प्रोफ़ाइल'},
    'ready_to_learn': {
      'en': 'Ready to learn something new?',
      'hi': 'कुछ नया सीखने के लिए तैयार हैं?'
    },
    'daily_quests': {'en': 'Daily Quests', 'hi': 'दैनिक लक्ष्य'},
    'continue_learning': {'en': 'Continue Learning', 'hi': 'सीखना जारी रखें'},
    'subject_progress': {'en': 'Subject Progress', 'hi': 'विषय प्रगति'},
    'recommended_activity': {
      'en': 'Recommended Activity',
      'hi': 'अनुशंसित गतिविधि'
    },
    'choose_subject': {
      'en': 'Choose a subject and continue your journey.',
      'hi': 'एक विषय चुनें और अपनी यात्रा जारी रखें।'
    },
    'chapters_offline': {
      'en': 'Chapters available offline',
      'hi': 'अध्याय ऑफ़लाइन उपलब्ध हैं'
    },
    'learn_through_quizzes': {
      'en': 'Learn through quizzes and challenges.',
      'hi': 'क्विज़ और चुनौतियों के माध्यम से सीखें।'
    },
    'your_achievements': {
      'en': 'Your learning achievements.',
      'hi': 'आपकी सीखने की उपलब्धियां।'
    },
    'badges': {'en': 'Badges', 'hi': 'बैज'},
    'learning_stats': {
      'en': 'Learning Statistics',
      'hi': 'सीखने के आँकड़े'
    },
    'completed_chapters': {
      'en': 'Completed Chapters',
      'hi': 'पूर्ण अध्याय'
    },
    'completed_quizzes': {
      'en': 'Completed Quizzes',
      'hi': 'पूर्ण क्विज़'
    },
    'current_streak': {'en': 'Current Streak', 'hi': 'वर्तमान स्ट्रीक'},
    'edit_profile': {'en': 'Edit Profile', 'hi': 'प्रोफ़ाइल संपादित करें'},
    'settings': {'en': 'Settings', 'hi': 'सेटिंग्स'},
    'theme': {'en': 'Theme', 'hi': 'थीम'},
    'language': {'en': 'Language / Medium', 'hi': 'भाषा / माध्यम'},
    'downloads': {'en': 'Offline Downloads', 'hi': 'ऑफ़लाइन डाउनलोड'},
    'notifications': {'en': 'Notifications', 'hi': 'सूचनाएं'},
    'ai_tutor': {'en': 'AI Doubt Solver', 'hi': 'AI शंका समाधान'},
    'parent_teacher': {
      'en': 'Parent / Teacher Dashboard',
      'hi': 'अभिभावक / शिक्षक डैशबोर्ड'
    },
    'about': {'en': 'About VidyaTri', 'hi': 'विद्यात्री के बारे में'},
    'logout': {'en': 'Logout', 'hi': 'लॉग आउट'},
    'offline_banner': {
      'en': 'You’re offline • Learning continues locally',
      'hi': 'आप ऑफ़लाइन हैं • सीखना स्थानीय रूप से जारी है'
    },
    'back_online': {
      'en': 'Back online • Progress synced',
      'hi': 'फिर से ऑनलाइन • प्रगति सिंक हो गई'
    },
  };
}
