import 'dart:ui' show lerpDouble;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'dart:ui' show lerpDouble;
import 'package:google_fonts/google_fonts.dart';

/// Liquid Glass color palette — dark & light with iOS vibe (SF Pro / Inter inspired).
abstract class LiquidGlassPalette {
  // Surface
  static const Color glassSurfaceDark = Color(0x1A1A2E);   // deep near-black
  static const Color glassSurfaceLight = Color(0xF8F9FC);  // near-white

  // Glass overlay (semi-transparent)
  static const Color glassOverlayDark = Color(0x1A3D5A);
  static const Color glassOverlayLight = Color(0xE6FFFFFF);

  // Borders
  static const Color glassBorderDark = Color(0x33FFFFFF);
  static const Color glassBorderLight = Color(0x33000000);

  // Inner highlight / refraction
  static const Color glassHighlightDark = Color(0x4DFFFFFF);
  static const Color glassHighlightLight = Color(0x1A000000);

  // Brand accent (iOS-style blue)
  static const Color accent = Color(0xFF0A84FF);
  static const Color accentDark = Color(0xFF3AA9FF);

  // Semantic
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFD60A);
  static const Color error = Color(0xFFFF3B30);

  // Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xB8B8C8);
  static const Color textPrimaryLight = Color(0xFF1D1D1F);
  static const Color textSecondaryLight = Color(0x8E8E93);

  // Background
  static const Color backgroundDark = Color(0xFF000000);
  static const Color backgroundLight = Color(0xFFF2F2F7);
}

/// ThemeExtension holding Liquid Glass design tokens so any widget can read them.
class LiquidGlassTheme extends ThemeExtension<LiquidGlassTheme> {
  final Color surface;
  final Color glassOverlay;
  final Color border;
  final Color highlight;
  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color accent;
  final Color accentDim;

  final double blurSigmaX;
  final double blurSigmaY;
  final double borderWidth;
  final double cardRadius;
  final double buttonRadius;

  const LiquidGlassTheme({
    required this.surface,
    required this.glassOverlay,
    required this.border,
    required this.highlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.accent,
    required this.accentDim,
    this.blurSigmaX = 20.0,
    this.blurSigmaY = 20.0,
    this.borderWidth = 1.0,
    this.cardRadius = 24.0,
    this.buttonRadius = 16.0,
  });

  @override
  LiquidGlassTheme copyWith({
    Color? surface,
    Color? glassOverlay,
    Color? border,
    Color? highlight,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? accent,
    Color? accentDim,
    double? blurSigmaX,
    double? blurSigmaY,
    double? borderWidth,
    double? cardRadius,
    double? buttonRadius,
  }) {
    return LiquidGlassTheme(
      surface: surface ?? this.surface,
      glassOverlay: glassOverlay ?? this.glassOverlay,
      border: border ?? this.border,
      highlight: highlight ?? this.highlight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      accent: accent ?? this.accent,
      accentDim: accentDim ?? this.accentDim,
      blurSigmaX: blurSigmaX ?? this.blurSigmaX,
      blurSigmaY: blurSigmaY ?? this.blurSigmaY,
      borderWidth: borderWidth ?? this.borderWidth,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
    );
  }

  @override
  LiquidGlassTheme lerp(covariant ThemeExtension<LiquidGlassTheme>? other, double t) {
    if (other is! LiquidGlassTheme) return this;
    return LiquidGlassTheme(
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      glassOverlay: Color.lerp(glassOverlay, other.glassOverlay, t) ?? glassOverlay,
      border: Color.lerp(border, other.border, t) ?? border,
      highlight: Color.lerp(highlight, other.highlight, t) ?? highlight,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      background: Color.lerp(background, other.background, t) ?? background,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentDim: Color.lerp(accentDim, other.accentDim, t) ?? accentDim,
      blurSigmaX: lerpDouble(blurSigmaX, other.blurSigmaX, t) ?? blurSigmaX,
      blurSigmaY: lerpDouble(blurSigmaY, other.blurSigmaY, t) ?? blurSigmaY,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t) ?? cardRadius,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t) ?? buttonRadius,
    );
  }
}

/// Builds the Material theme with Liquid Glass tokens applied via [ThemeExtension].
class LiquidGlassThemeData {
  static LiquidGlassTheme dark() => const LiquidGlassTheme(
        surface: LiquidGlassPalette.glassSurfaceDark,
        glassOverlay: LiquidGlassPalette.glassOverlayDark,
        border: LiquidGlassPalette.glassBorderDark,
        highlight: LiquidGlassPalette.glassHighlightDark,
        textPrimary: LiquidGlassPalette.textPrimaryDark,
        textSecondary: LiquidGlassPalette.textSecondaryDark,
        background: LiquidGlassPalette.backgroundDark,
        accent: LiquidGlassPalette.accentDark,
        accentDim: Color(0x800A84FF),
        blurSigmaX: 22.0,
        blurSigmaY: 22.0,
        borderWidth: 1.0,
        cardRadius: 26.0,
        buttonRadius: 18.0,
      );

  static LiquidGlassTheme light() => const LiquidGlassTheme(
        surface: LiquidGlassPalette.glassSurfaceLight,
        glassOverlay: LiquidGlassPalette.glassOverlayLight,
        border: LiquidGlassPalette.glassBorderLight,
        highlight: LiquidGlassPalette.glassHighlightLight,
        textPrimary: LiquidGlassPalette.textPrimaryLight,
        textSecondary: LiquidGlassPalette.textSecondaryLight,
        background: LiquidGlassPalette.backgroundLight,
        accent: LiquidGlassPalette.accent,
        accentDim: Color(0x4D0A84FF),
        blurSigmaX: 18.0,
        blurSigmaY: 18.0,
        borderWidth: 1.0,
        cardRadius: 26.0,
        buttonRadius: 18.0,
      );

  /// Material ThemeData (dark) with SF Pro typography and Liquid Glass tokens.
  static ThemeData darkTheme() {
    final glass = dark();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: glass.background,
      colorScheme: const ColorScheme.dark(
        primary: LiquidGlassPalette.accentDark,
        surface: LiquidGlassPalette.glassSurfaceDark,
        background: LiquidGlassPalette.backgroundDark,
        onPrimary: Colors.white,
        onSurface: LiquidGlassPalette.textPrimaryDark,
      ),
      textTheme: _textTheme(
        primary: LiquidGlassPalette.textPrimaryDark,
        secondary: LiquidGlassPalette.textSecondaryDark,
      ),
      extensions: [glass],
    );
  }

  /// Material ThemeData (light) with SF Pro typography and Liquid Glass tokens.
  static ThemeData lightTheme() {
    final glass = light();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: glass.background,
      colorScheme: const ColorScheme.light(
        primary: LiquidGlassPalette.accent,
        surface: LiquidGlassPalette.glassSurfaceLight,
        background: LiquidGlassPalette.backgroundLight,
        onPrimary: Colors.white,
        onSurface: LiquidGlassPalette.textPrimaryLight,
      ),
      textTheme: _textTheme(
        primary: LiquidGlassPalette.textPrimaryLight,
        secondary: LiquidGlassPalette.textSecondaryLight,
      ),
      extensions: [light()],
    );
  }

  static TextTheme _textTheme({required Color primary, required Color secondary}) {
    // SF Pro is a proprietary Apple font, not on Google Fonts.
    // Use Inter as base, then override fontFamily to 'SFProDisplay'
    // (declared in pubspec.yaml fonts section).
    return GoogleFonts.interTextTheme(
      TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 56,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: -0.25,
        ),
        titleLarge: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: primary,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: secondary,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontFamily: 'SFProDisplay',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Convenience to read LiquidGlassTheme from context.
extension LiquidGlassThemeContext on BuildContext {
  LiquidGlassTheme get glass => Theme.of(this).extension<LiquidGlassTheme>()!;
}

// Add this extension at the end of the file
extension LiquidGlassThemeContext on BuildContext {
  LiquidGlassTheme get glass =>
      Theme.of(this).extension<LiquidGlassTheme>() ?? LiquidGlassTheme();
}

extension LiquidGlassThemeContext on BuildContext {
  LiquidGlassTheme get glass =>
      Theme.of(this).extension<LiquidGlassTheme>() ?? LiquidGlassTheme();
}

extension LiquidGlassThemeContext on BuildContext {
  LiquidGlassTheme get glass =>
      Theme.of(this).extension<LiquidGlassTheme>() ?? LiquidGlassTheme();
}
