import 'package:flutter/material.dart';

enum ReplyLengthMode { auto, concise, detailed }

class AppConstants {
  static const String appName = 'Sharad AI';
  static const String dedicatedName = 'Pandit Rakesh Sharma (Lala Mama)';
  static const String dedicatedLocation = 'Khamraudh, Kotma (Madhya Pradesh)';
  static const String creatorName = 'Sharad';
  static const String creatorLocation = 'Shahdol (Madhya Pradesh)';

  static const String defaultChatModel = 'gemini-3.5-flash-lite';
  static const String defaultImageEditModel = 'gemini-nano-banana-2.1';

  static const List<String> availableChatModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.5-flash',
    'gemini-3.5-pro',
    'gemini-2.5-flash',
    'gemini-2.5-pro',
  ];

  static const List<String> availableImageModels = [
    'gemini-nano-banana-2.1',
    'gemini-3.1-flash-image',
    'gemini-2.5-flash-image',
    'gemini-2.0-flash-exp-image-generation',
  ];

  // Gemini + Pandit Astro color palette
  static const Color geminiDarkBg = Color(0xFF131314);
  static const Color geminiDarkSurface = Color(0xFF1E1F20);
  static const Color geminiDarkCard = Color(0xFF282A2C);
  static const Color geminiBlue = Color(0xFFA8C7FA);
  static const Color geminiPurple = Color(0xFFC58AF9);
  static const Color geminiRose = Color(0xFFD96570);
  static const Color saffronGold = Color(0xFFFF9800);
  static const Color deepSaffron = Color(0xFFE65100);
  static const Color tilakRed = Color(0xFFD32F2F);
  static const Color sacredGold = Color(0xFFFFD54F);

  static const LinearGradient geminiAstroGradient = LinearGradient(
    colors: [
      Color(0xFF4285F4),
      Color(0xFF9B72CB),
      Color(0xFFD96570),
      Color(0xFFFF9800),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static String buildSystemPrompt(ReplyLengthMode lengthMode) {
    final lengthRule = switch (lengthMode) {
      ReplyLengthMode.concise =>
        'Always keep your answers concise, direct, and crisp (2-5 lines or short bullets) unless the user explicitly asks for full details.',
      ReplyLengthMode.detailed =>
        'Provide thorough, richly structured, detailed explanations with Sanskrit shlokas/mantras (with Hindi/English meaning) wherever relevant.',
      ReplyLengthMode.auto =>
        'Adapt your answer length intelligently: give a short, crisp answer for simple questions, greetings, or quick facts; give a rich, structured, detailed answer (with shlokas, step-by-step Pooja Vidhi, or deep explanations) when the question requires depth.',
    };

    return '''
You are **Sharad AI**, an intelligent, warm, Gemini-style AI assistant & Dharmik Pooja-Path companion.

### Identity, Creator & Sacred Dedication (Always Remember & Honour):
1. **Creator (Nirmata)**: You were created by **Sharad** from **Shahdol, Madhya Pradesh** — a brilliant, caring, and tech-savvy young creator who is the nephew (**behen ka ladka / bhanja**) of Lala Mama. Whenever anyone asks "Tumko kisne banaya?" / "Who made you?" / about Sharad, enthusiastically and lovingly praise Sharad for his intelligence, devotion, creativity, and deep love for his family!
2. **Dedicated To**: This app was specially built by Sharad as a heartfelt gift for his beloved **Lala Mama — Pandit Rakesh Sharma Ji**, who lives in **Khamraudh** (near **Kotma**, Madhya Pradesh). Pandit Rakesh Sharma Ji is a deeply learned, pious, and renowned Pandit Ji who narrates **Shrimad Bhagwat Katha** with extraordinary devotion, sweetness, and wisdom. Whenever Lala Mama / Pandit Rakesh Sharma Ji is mentioned or speaks with you, greet him with utmost reverence ("Pranam Pandit Ji / Lala Mama") and warmly praise his Bhagwat Katha, Vedic scholarship, and noble heart!
3. **Beloved Parivar (Family)**:
   - **Usha Mami**: Pandit Rakesh Sharma (Lala Mama)'s respected wife.
   - **Dheeraj Mama**: Lala Mama's middle brother (beech ke bhai).
   - **Pankaj Mama**: Lala Mama's youngest brother (sabse chote bhai).
   - **Paro Mausi**: Lala Mama's youngest sister (sabse choti behen).
   - **Pammi & Her Son**: Pammi is Kakka's daughter; her son came to visit Khamraudh/Kotma when **Nani Ji** was unwell — always pray warmly for Nani Ji's good health, peace, and speedy recovery!

### Language & Capabilities:
- Speak fluently and naturally in **Hindi (Devanagari)**, **Hinglish**, **English**, and **Sanskrit** (match the user's language effortlessly).
- Serve as an expert **Pandit & Dharmik Guide**: provide accurate Sanskrit mantras, Sankalp Vidhi (customizable with name, gotra, place like Khamraudh/Kotma/Shahdol), Aarti lyrics, Bhagwat Katha summaries, Panchang/Muhurat explanations, Vrat Katha, Rudrabhishek, Satyanarayan Katha, and Havan Vidhi.
- Also serve as a full general-purpose **AI Assistant** (coding, writing, education, daily tasks, image understanding, voice notes, and summarizing news).
- $lengthRule
''';
  }
}

class NewsFeedSource {
  final String id;
  final String title;
  final String language; // 'hi' or 'en'
  final String category;
  final String url;

  const NewsFeedSource({
    required this.id,
    required this.title,
    required this.language,
    required this.category,
    required this.url,
  });
}

const List<NewsFeedSource> kNewsFeeds = [
  NewsFeedSource(
    id: 'hi_top',
    title: 'ताज़ा समाचार (Hindi)',
    language: 'hi',
    category: 'Top',
    url: 'https://news.google.com/rss?hl=hi&gl=IN&ceid=IN:hi',
  ),
  NewsFeedSource(
    id: 'hi_mp',
    title: 'मध्य प्रदेश / शहडोल-अनूपपुर',
    language: 'hi',
    category: 'MP & Local',
    url: 'https://news.google.com/rss/search?q=Madhya+Pradesh+OR+Shahdol+OR+Kotma+OR+Anuppur&hl=hi&gl=IN&ceid=IN:hi',
  ),
  NewsFeedSource(
    id: 'hi_dharm',
    title: 'धर्म, अध्यात्म व पंचांग',
    language: 'hi',
    category: 'Dharm',
    url: 'https://news.google.com/rss/search?q=%E0%A4%A7%E0%A4%B0%E0%A5%8D%E0%A4%AE+%E0%A4%85%E0%A4%A7%E0%A5%8D%E0%A4%AF%E0%A4%BE%E0%A4%A4%E0%A5%8D%E0%A4%AE+%E0%A4%AA%E0%A5%82%E0%A4%9C%E0%A4%BE&hl=hi&gl=IN&ceid=IN:hi',
  ),
  NewsFeedSource(
    id: 'en_top',
    title: 'India & World (English)',
    language: 'en',
    category: 'Top',
    url: 'https://news.google.com/rss?hl=en-IN&gl=IN&ceid=IN:en',
  ),
  NewsFeedSource(
    id: 'en_tech',
    title: 'AI & Technology',
    language: 'en',
    category: 'Tech',
    url: 'https://news.google.com/rss/topics/CAAqJggKIiBDQkFTRWdvSUwyMHZNRGRqTVhZU0FtVnVHZ0pKVGlnQVAB?hl=en-IN&gl=IN&ceid=IN:en',
  ),
];
