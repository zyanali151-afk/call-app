import 'dart:ui' show ImageFilter;
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';

/// A Liquid Glass card with true glassmorphism:
/// - [BackdropFilter] blur (sigma 15-25)
/// - Semi-transparent overlay (10-15% opacity)
/// - 1px semi-transparent white border
/// - Inner highlight gradient for light refraction
/// - Soft drop shadow
class LiquidGlassCard extends StatelessWidget {
  final double? width;
  final double? height;
  final Widget child;
  final double blurSigmaX;
  final double blurSigmaY;
  final double borderWidth;
  final double radius;
  final Color? overlayColor;
  final Color? borderColor;
  final Color? highlightColor;
  final BoxShape shape;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool animateOnTap;
  final Border? customBorder;

  const LiquidGlassCard({
    this.width,
    this.height,
    super.key,
    required this.child,
    this.blurSigmaX = 20.0,
    this.blurSigmaY = 20.0,
    this.borderWidth = 1.0,
    this.radius = 24.0,
    this.overlayColor,
    this.borderColor,
    this.highlightColor,
    this.shape = BoxShape.rectangle,
    this.padding,
    this.onTap,
    this.animateOnTap = true,
    this.customBorder,
  });

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    final overlay = overlayColor ?? glass.glassOverlay.withOpacity(0.12);
    final border = borderColor ?? glass.border;
    final highlight = highlightColor ?? glass.highlight;

    final card = Container(
      padding: padding,
      decoration: ShapeDecoration(
        shape: shape == BoxShape.circle
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        color: glass.surface.withOpacity(0.55),
        shadows: const [
          // Soft ambient shadow beneath the glass
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 10),
          ),
          // Inner refraction highlight (top-left)
          BoxShadow(
            color: Colors.white12,
            blurRadius: 2,
            spreadRadius: -1,
            offset: Offset(-1, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape == BoxShape.circle
            ? BorderRadius.circular(radius)
            : BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigmaX, sigmaY: blurSigmaY),
          child: Container(
            decoration: BoxDecoration(
              color: overlay,
              border: customBorder ??
                  Border.all(
                    color: border.withOpacity(0.5),
                    width: borderWidth,
                  ),
              // Inner highlight gradient for light refraction (top edge)
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  highlight.withOpacity(0.35),
                  highlight.withOpacity(0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap == null) return card;

    return _GlassTapRegion(
      child: card,
      onTap: onTap ?? () {},
      animate: animateOnTap,
      glass: glass,
    );
  }
}

/// Tap region with subtle scale micro-interaction and haptics.
class _GlassTapRegion extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool animate;
  final LiquidGlassTheme glass;

  const _GlassTapRegion({
    required this.child,
    required this.onTap,
    required this.animate,
    required this.glass,
  });

  @override
  State<_GlassTapRegion> createState() => _GlassTapRegionState();
}

class _GlassTapRegionState extends State<_GlassTapRegion> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() => _scale = 0.96);
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _scale = 1.0);
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOutCubic,
        child: widget.animate
            ? widget.child.animate().scale(
                delay: const Duration(milliseconds: 100),
                curve: Curves.easeInOutCubic,
              )
            : widget.child,
      ),
    );
  }
}

/// A bordered glass container variant without blur (for keypad, small pills).
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color? borderColor;
  final Color? fillColor;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.radius = 14.0,
    this.borderColor,
    this.fillColor,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final fill = fillColor ?? glass.glassOverlay.withOpacity(0.10);
    final border = borderColor ?? glass.border;

    final widget = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border.withOpacity(0.5), width: 1.0),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );

    if (onTap == null) return widget;
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(radius),
      child: widget,
    );
  }
}
