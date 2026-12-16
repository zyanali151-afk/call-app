import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:call_app/core/theme/app_theme.dart';
import 'package:call_app/core/widgets/widgets.dart';

/// About page showcasing the app and credits.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = context.glass;

    return Scaffold(
      backgroundColor: glass.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: glass.textPrimary,
        title: const Text('About'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // App logo/brand
              LiquidGlassCard(
                radius: 60,
                width: 120,
                height: 120,
                child: Center(
                  child: Icon(Icons.phone_rounded,
                      size: 56, color: glass.accent),
                ),
              ).animate().scale(
                  delay: 200.ms, curve: Curves.easeInOutCubic),
              const SizedBox(height: 32),

              // App name
              Text(
                'Call App',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: glass.textPrimary,
                  letterSpacing: -1,
                ),
              ).animate().fadeIn(delay: 400.ms, curve: Curves.easeInOutCubic),

              // Tagline
              const SizedBox(height: 8),
              Text(
                'Premium Android Calling & Voicemail',
                style: TextStyle(
                  fontSize: 16,
                  color: glass.textSecondary,
                ),
              ).animate().fadeIn(delay: 600.ms, curve: Curves.easeInOutCubic),

              const SizedBox(height: 32),

              // Credits divider
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.drag_handle, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  const VerticalDivider(color: Colors.grey, width: 1),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 32),

              // Made by section
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.person, size: 20, color: Colors.grey),
                  SizedBox(width: 8),
                  Text(
                    'From Son',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 700.ms, curve: Curves.easeInOutCubic),

              const SizedBox(height: 4),
              const Text(
                'for Mom',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ).animate().fadeIn(delay: 800.ms, curve: Curves.easeInOutCubic),

              const SizedBox(height: 4),
              const Text(
                'Made with ❤️ by BuiltXStudios',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ).animate().fadeIn(delay: 900.ms, curve: Curves.easeInOutCubic),

              const Spacer(),

              // Version info
              LiquidGlassContainer(
                radius: 12,
                padding: const EdgeInsets.all(12),
                child: const Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ).animate().fadeIn(delay: 1000.ms, curve: Curves.easeInOutCubic),

              const SizedBox(height: 24),

              // Close button
              LiquidGlassButton(
                onPressed: () => Navigator.pop(context),
                variant: LiquidGlassButtonVariant.ghost,
                width: 140,
                height: 48,
                radius: 24,
                child: const Text('Close'),
              ).animate().fadeIn(delay: 1100.ms, curve: Curves.easeInOutCubic),
            ],
          ),
        ),
      ),
    );
  }
}
