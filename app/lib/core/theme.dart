import 'package:flutter/material.dart';

const ink = Color(0xFF15130F);
const chalk = Color(0xFFFAF8F3);
const kMustard = Color(0xFFF4B63F);
const kSky = Color(0xFF9DB8FF);
const kMint = Color(0xFF86D6AC);
const kPink = Color(0xFFF6A5C0);
const kLilac = Color(0xFFC9B0F2);
const kCourseColors = [kMustard, kSky, kMint, kPink, kLilac];

const categoryLabels = {
  'notes': 'Notes',
  'question_paper': 'Question paper',
  'record': 'Record',
  'question_bank': 'Question bank',
};
const categoryPlurals = {
  'notes': 'Notes',
  'question_paper': 'Papers',
  'record': 'Records',
  'question_bank': 'Question banks',
};

Color categoryColor(String c) => switch (c) {
      'question_paper' => kMustard,
      'record' => kMint,
      'question_bank' => kPink,
      _ => kSky,
    };

TextStyle head(double size, [Color? color]) => TextStyle(
      fontFamily: 'Bricolage',
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -size * 0.02,
      color: color,
    );

TextStyle body(double size, [Color? color, FontWeight weight = FontWeight.w500]) =>
    TextStyle(
      fontFamily: 'Instrument',
      fontSize: size,
      fontWeight: weight,
      height: 1.35,
      color: color,
    );

/// Neo-brutalist colours. [line] is used for borders and main text.
class NeoColors extends ThemeExtension<NeoColors> {
  const NeoColors({
    required this.line,
    required this.shadow,
    required this.card,
    required this.paper,
    required this.mute,
    required this.accent,
  });

  final Color line, shadow, card, paper, mute, accent;

  @override
  NeoColors copyWith({
    Color? line,
    Color? shadow,
    Color? card,
    Color? paper,
    Color? mute,
    Color? accent,
  }) =>
      NeoColors(
        line: line ?? this.line,
        shadow: shadow ?? this.shadow,
        card: card ?? this.card,
        paper: paper ?? this.paper,
        mute: mute ?? this.mute,
        accent: accent ?? this.accent,
      );

  @override
  NeoColors lerp(ThemeExtension<NeoColors>? other, double t) {
    if (other is! NeoColors) return this;
    return NeoColors(
      line: Color.lerp(line, other.line, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      card: Color.lerp(card, other.card, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

extension NeoContext on BuildContext {
  NeoColors get neo => Theme.of(this).extension<NeoColors>()!;
}

class AppTheme {
  static ThemeData light(Color accent) => _build(Brightness.light, accent, false);
  static ThemeData dark(Color accent, {bool amoled = false}) =>
      _build(Brightness.dark, accent, amoled);

  static ThemeData _build(Brightness b, Color accent, bool amoled) {
    final dark = b == Brightness.dark;
    final paper = dark ? (amoled ? Colors.black : ink) : chalk;
    final card = dark
        ? (amoled ? const Color(0xFF111111) : const Color(0xFF211E18))
        : Colors.white;
    final line = dark ? chalk : ink;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Instrument',
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(
        primary: accent,
        onPrimary: ink,
        surface: paper,
        onSurface: line,
        outline: line,
      ),
      scaffoldBackgroundColor: paper,
      extensions: [
        NeoColors(
          line: line,
          shadow: dark ? accent : ink,
          card: card,
          paper: paper,
          mute: dark ? const Color(0xFFB5AD9C) : const Color(0xFF5E574B),
          accent: accent,
        ),
      ],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: line,
        contentTextStyle: body(15, paper, FontWeight.w700),
        shape: buttonShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: line, width: 2.5),
        ),
        titleTextStyle: head(22, line),
        contentTextStyle: body(16, line),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: line, width: 2.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: ink,
          side: BorderSide(color: line, width: 2.5),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: line),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? ink : line),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? accent : card),
        trackOutlineColor: WidgetStatePropertyAll(line),
        trackOutlineWidth: const WidgetStatePropertyAll(2.5),
      ),
    );
  }
}
