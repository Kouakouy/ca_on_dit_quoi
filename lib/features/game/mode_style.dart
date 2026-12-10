import 'package:flutter/material.dart';

import 'game_data.dart';

class ModeStyle {
  const ModeStyle({
    required this.name,
    required this.background,
    required this.foreground,
    required this.artworkKey,
  });

  final String name;
  final Color background;
  final Color foreground;
  final String artworkKey;
}

ModeStyle modeStyle(GameMode? mode) {
  final foreground = _parseColor(mode?.accentColor) ?? const Color(0xFF17623C);
  return ModeStyle(
    name: mode?.name ?? 'Partie',
    background: Color.lerp(Colors.white, foreground, .12)!,
    foreground: foreground,
    artworkKey: mode?.artworkKey ?? 'generic',
  );
}

Color? _parseColor(String? value) {
  if (value == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
    return null;
  }
  return Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);
}
