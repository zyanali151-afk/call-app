import 'dart:ui' show ImageFilter;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';

/// Liquid Glass button variants.
enum LiquidGlassButtonVariant {
  primary,   // filled accent glass
  ghost,     // transparent glass with tinted border/text
  danger,    // red error glass
  success,   // green success glass
}

/// A premium Liquid Glass button with:
/// - Glassmorphism (blur + border + highlight)
/// - Spring physics scale press animation (Curves.easeInOutCubic)
/// - Haptic feedback on press
/// - Large rounded corners (iOS vibe)
class LiquidGlassButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final LiquidGlassButtonVariant variant;
  final double width;
  final double height;
  final double radius;
  final bool enabled;
  final bool loading;
  final Widget? loadingIndicator;
  final EdgeInsetsGeometry? padding;

  const LiquidGlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.variant = LiquidGlassButtonVariant.primary,
    this.width = double.infinity,
    this.height = 56.0,
    this.radius = 16.0,
    this.enabled = true,
    this.loading = false,
    this.loadingIndicator,
    this.padding,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  double _scale = 1.0;

  void _handleTapDown(TapDownDetails details) {
    if (!widget.enabled || widget.loading) return;
    setState(() => _scale = 0.94);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.enabled || widget.loading) return;
    setState(() => _scale = 1.0);
    if (widget.enabled) widget.onPressed();
  }

  void _handleTapCancel() {
    if (!widget.enabled || widget.loading) return;
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    // Resolve colors by variant
    final (Color fill, Color border, Color text, Color highlight) =
        _resolveVariant(glass);

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOutCubic,
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.enabled ? fill : fill.withOpacity(0.35),
        borderRadius: BorderRadius.circular(widget.radius),
        border: widget.enabled
            ? Border.all(color: widget.enabled ? border : border.withOpacity(0.25), width: 1.0)
            : null,
        boxShadow: widget.enabled
            ? const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 16,
                  spreadRadius: 0,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white12,
                  blurRadius: 1,
                  spreadRadius: -1,
                  offset: Offset(-1, -1),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: glass.blurSigmaX * 0.6, sigmaY: glass.blurSigmaY * 0.6),
          child: Center(
            child: widget.loading
                ? (widget.loadingIndicator ??
                    CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(text),
                    ))
                : DefaultTextStyle.merge(
                    style: TextStyle(
                      color: widget.enabled ? text : text.withOpacity(0.7),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                    child: widget.child,
                  ),
          ),
        ),
      ),
    );

    final tappable = GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeInOutCubic,
        child: content,
      ),
    );

    return tappable.animate().fade(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  (Color, Color, Color, Color) _resolveVariant(LiquidGlassTheme glass) {
    switch (widget.variant) {
      case LiquidGlassButtonVariant.primary:
        return (glass.accent.withOpacity(0.9), glass.accent, Colors.white, Colors.white);
      case LiquidGlassButtonVariant.ghost:
        return (Colors.transparent, glass.border, glass.textPrimary, glass.highlight);
      case LiquidGlassButtonVariant.danger:
        return (context.glass.accent.withOpacity(0.9), context.glass.accent, Colors.white, Colors.white);
      case LiquidGlassButtonVariant.success:
        return (context.glass.accent.withOpacity(0.9), context.glass.accent, Colors.white, Colors.white);
    }
  }
}

/// Palette constants are inherited from LiquidGlassTheme in app_theme.dart.
