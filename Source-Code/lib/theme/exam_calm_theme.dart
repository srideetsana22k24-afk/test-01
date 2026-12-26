import 'package:flutter/material.dart';

/// Semantic color tokens for ExamCalm.
///
/// Warm, reassuring palette with soft lavender, muted blue, cream backgrounds,
/// gentle sage green accents, and warm sand — avoiding alarm reds and harsh black.
@immutable
class ExamCalmPalette extends ThemeExtension<ExamCalmPalette> {
  const ExamCalmPalette({
    required this.canvas,
    required this.surface,
    required this.elevated,
    required this.soft,
    required this.border,
    required this.borderStrong,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.lavender,
    required this.lavenderTint,
    required this.lavenderTintStrong,
    required this.blue,
    required this.blueTint,
    required this.blueTintStrong,
    required this.sage,
    required this.sageTint,
    required this.sageTintStrong,
    required this.sand,
    required this.sandTint,
    required this.sandTintStrong,
    required this.onAccent,
  });

  final Color canvas;
  final Color surface;
  final Color elevated;
  final Color soft;
  final Color border;
  final Color borderStrong;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color lavender;
  final Color lavenderTint;
  final Color lavenderTintStrong;
  final Color blue;
  final Color blueTint;
  final Color blueTintStrong;
  final Color sage;
  final Color sageTint;
  final Color sageTintStrong;
  final Color sand;
  final Color sandTint;
  final Color sandTintStrong;
  final Color onAccent;

  static const light = ExamCalmPalette(
    canvas: Color(0xFFFAF7F2),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFFFFDF9),
    soft: Color(0xFFF2EDE5),
    border: Color(0xFFE6DFD5),
    borderStrong: Color(0xFF968FA3),
    inkPrimary: Color(0xFF2C2836),
    inkSecondary: Color(0xFF534E61),
    inkMuted: Color(0xFF666075),
    lavender: Color(0xFF6653A6),
    lavenderTint: Color(0xFFF0EBFA),
    lavenderTintStrong: Color(0xFFE3DAF5),
    blue: Color(0xFF406B93),
    blueTint: Color(0xFFEBF2F9),
    blueTintStrong: Color(0xFFDCE8F5),
    sage: Color(0xFF3D755E),
    sageTint: Color(0xFFEAF4EF),
    sageTintStrong: Color(0xFFD8ECE2),
    sand: Color(0xFF826137),
    sandTint: Color(0xFFFAF2E6),
    sandTintStrong: Color(0xFFF1E3CE),
    onAccent: Color(0xFFFFFFFF),
  );

  static const evening = ExamCalmPalette(
    canvas: Color(0xFF1F1E29),
    surface: Color(0xFF292836),
    elevated: Color(0xFF2F2D3E),
    soft: Color(0xFF333144),
    border: Color(0xFF3D3A50),
    borderStrong: Color(0xFF8B859E),
    inkPrimary: Color(0xFFF2EEF7),
    inkSecondary: Color(0xFFCBC5D6),
    inkMuted: Color(0xFFB0A9BF),
    lavender: Color(0xFFB9ABF0),
    lavenderTint: Color(0xFF342F4B),
    lavenderTintStrong: Color(0xFF413A5C),
    blue: Color(0xFF96BEE3),
    blueTint: Color(0xFF263445),
    blueTintStrong: Color(0xFF304258),
    sage: Color(0xFF8FD1B5),
    sageTint: Color(0xFF243831),
    sageTintStrong: Color(0xFF2D473E),
    sand: Color(0xFFE3C194),
    sandTint: Color(0xFF3A3228),
    sandTintStrong: Color(0xFF4A3F32),
    onAccent: Color(0xFF1C1A26),
  );

  Color accentFor(String tone) {
    switch (tone) {
      case 'blue':
        return blue;
      case 'sage':
        return sage;
      case 'sand':
        return sand;
      case 'lavender':
      default:
        return lavender;
    }
  }

  Color tintFor(String tone) {
    switch (tone) {
      case 'blue':
        return blueTint;
      case 'sage':
        return sageTint;
      case 'sand':
        return sandTint;
      case 'lavender':
      default:
        return lavenderTint;
    }
  }

  Color strongTintFor(String tone) {
    switch (tone) {
      case 'blue':
        return blueTintStrong;
      case 'sage':
        return sageTintStrong;
      case 'sand':
        return sandTintStrong;
      case 'lavender':
      default:
        return lavenderTintStrong;
    }
  }

  @override
  ExamCalmPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? elevated,
    Color? soft,
    Color? border,
    Color? borderStrong,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? lavender,
    Color? lavenderTint,
    Color? lavenderTintStrong,
    Color? blue,
    Color? blueTint,
    Color? blueTintStrong,
    Color? sage,
    Color? sageTint,
    Color? sageTintStrong,
    Color? sand,
    Color? sandTint,
    Color? sandTintStrong,
    Color? onAccent,
  }) {
    return ExamCalmPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      soft: soft ?? this.soft,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      lavender: lavender ?? this.lavender,
      lavenderTint: lavenderTint ?? this.lavenderTint,
      lavenderTintStrong: lavenderTintStrong ?? this.lavenderTintStrong,
      blue: blue ?? this.blue,
      blueTint: blueTint ?? this.blueTint,
      blueTintStrong: blueTintStrong ?? this.blueTintStrong,
      sage: sage ?? this.sage,
      sageTint: sageTint ?? this.sageTint,
      sageTintStrong: sageTintStrong ?? this.sageTintStrong,
      sand: sand ?? this.sand,
      sandTint: sandTint ?? this.sandTint,
      sandTintStrong: sandTintStrong ?? this.sandTintStrong,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  ExamCalmPalette lerp(ThemeExtension<ExamCalmPalette>? other, double t) {
    if (other is! ExamCalmPalette) return this;
    return ExamCalmPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      lavenderTint: Color.lerp(lavenderTint, other.lavenderTint, t)!,
      lavenderTintStrong: Color.lerp(lavenderTintStrong, other.lavenderTintStrong, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      blueTint: Color.lerp(blueTint, other.blueTint, t)!,
      blueTintStrong: Color.lerp(blueTintStrong, other.blueTintStrong, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageTint: Color.lerp(sageTint, other.sageTint, t)!,
      sageTintStrong: Color.lerp(sageTintStrong, other.sageTintStrong, t)!,
      sand: Color.lerp(sand, other.sand, t)!,
      sandTint: Color.lerp(sandTint, other.sandTint, t)!,
      sandTintStrong: Color.lerp(sandTintStrong, other.sandTintStrong, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

extension ExamCalmThemeContext on BuildContext {
  ExamCalmPalette get calm =>
      Theme.of(this).extension<ExamCalmPalette>() ?? ExamCalmPalette.light;
}

class ExamCalmTheme {
  ExamCalmTheme._();

  static ThemeData build(ExamCalmPalette p, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.lavender,
      onPrimary: p.onAccent,
      primaryContainer: p.lavenderTint,
      onPrimaryContainer: p.lavender,
      secondary: p.sage,
      onSecondary: p.onAccent,
      secondaryContainer: p.sageTint,
      onSecondaryContainer: p.sage,
      tertiary: p.blue,
      onTertiary: p.onAccent,
      tertiaryContainer: p.blueTint,
      onTertiaryContainer: p.blue,
      error: p.sand,
      onError: p.onAccent,
      surface: p.surface,
      onSurface: p.inkPrimary,
      onSurfaceVariant: p.inkSecondary,
      outline: p.borderStrong,
      outlineVariant: p.border,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.elevated,
      surfaceContainer: p.soft,
      surfaceContainerHigh: p.lavenderTint,
      surfaceContainerHighest: p.lavenderTintStrong,
    );

    final baseText = (isLight ? ThemeData.light() : ThemeData.dark()).textTheme;
    final textTheme = baseText.copyWith(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.6,
        color: p.inkPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
        color: p.inkPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: p.inkPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: p.inkPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.55,
        color: p.inkPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.5,
        color: p.inkSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: 1.45,
        color: p.inkMuted,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: p.inkPrimary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.canvas,
      focusColor: p.lavender.withValues(alpha: 0.16),
      hoverColor: p.lavender.withValues(alpha: 0.08),
      highlightColor: p.lavender.withValues(alpha: 0.1),
      textTheme: textTheme,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas.withValues(alpha: 0.94),
        foregroundColor: p.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderStrong.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.lavender, width: 1.8),
        ),
        labelStyle: TextStyle(color: p.inkSecondary),
        hintStyle: TextStyle(color: p.inkMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.lavender,
          foregroundColor: p.onAccent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.inkPrimary,
          side: BorderSide(color: p.border),
          backgroundColor: p.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.lavender,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.inkPrimary,
        contentTextStyle: TextStyle(color: p.canvas, fontSize: 13.5, fontWeight: FontWeight.w500),
        shape: const StadiumBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        elevation: 0,
        indicatorColor: p.lavenderTint,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? p.lavender : p.inkSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? p.lavender : p.inkSecondary,
            size: 22,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.border),
        ),
      ),
    );
  }

  static ThemeData get light => build(ExamCalmPalette.light, Brightness.light);
  static ThemeData get evening => build(ExamCalmPalette.evening, Brightness.dark);
}
