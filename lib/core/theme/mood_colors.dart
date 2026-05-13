import 'package:flutter/material.dart';

enum Mood {
  red,
  orange,
  yellow,
  green,
  blue,
  none,
}

class MoodColors {
  const MoodColors._();

  static const Map<Mood, Color> light = {
    Mood.red: Color(0xFFE57373),
    Mood.orange: Color(0xFFFFB74D),
    Mood.yellow: Color(0xFFFFE082),
    Mood.green: Color(0xFF81C784),
    Mood.blue: Color(0xFF64B5F6),
    Mood.none: Color(0xFFE0E0E0),
  };

  static const Map<Mood, Color> dark = {
    Mood.red: Color(0xFFB71C1C),
    Mood.orange: Color(0xFFE65100),
    Mood.yellow: Color(0xFFF57F17),
    Mood.green: Color(0xFF2E7D32),
    Mood.blue: Color(0xFF1565C0),
    Mood.none: Color(0xFF424242),
  };

  static Color of(Mood mood, Brightness brightness) =>
      brightness == Brightness.dark ? dark[mood]! : light[mood]!;
}
