import 'package:flutter/material.dart';

enum DevotionalCategory { aarti, chalisa, mantraStotra }

class AartiItem {
  final String id;
  final String titleHi;
  final String titleEn;
  final String deity;
  final DevotionalCategory category;
  final Color accentColor;
  final String iconEmoji;
  final String lyricsHi;
  final String lyricsHinglish;
  final String significance;

  const AartiItem({
    required this.id,
    required this.titleHi,
    required this.titleEn,
    required this.deity,
    required this.category,
    required this.accentColor,
    required this.iconEmoji,
    required this.lyricsHi,
    required this.lyricsHinglish,
    required this.significance,
  });
}
