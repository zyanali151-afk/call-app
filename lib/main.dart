import 'package:call_app/core/theme/theme.dart';
import 'package:call_app/core/widgets/widgets.dart';
import 'package:call_app/features/calls/calls.dart';
import 'package:call_app/core/providers/call_providers.dart';
import 'package:call_app/core/models/call_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: CallApp()));
}

/// Root application using the Liquid Glass design system.
class CallApp extends ConsumerWidget {
  const CallApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callNotifierProvider);

    // Show full-screen call UI when a call is active/ringing/connecting.
    final showCallUI =
        call.state != CallState.idle && call.state != CallState.ended;

    return MaterialApp(
      title: 'Call App',
      debugShowCheckedModeBanner: false,
      theme: LiquidGlassThemeData.lightTheme(),
      darkTheme: LiquidGlassThemeData.darkTheme(),
      themeMode: ThemeMode.dark,
      home: showCallUI ? const CallScreen() : const LiquidGlassDemo(),
    );
  }
}

/// Showcase of the Liquid Glass design system tokens.
class LiquidGlassDemo extends StatelessWidget {
  const LiquidGlassDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;

    return Scaffold(
      backgroundColor: glass.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                _HeroPanel(),
                SizedBox(height: 24),
                _ButtonRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return LiquidGlassCard(
      radius: 30,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.phone_rounded, size: 80, color: Colors.white),
          const SizedBox(height: 20),
          Text(
            'Call App',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: glass.textPrimary,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Liquid Glass Dialer',
            style: TextStyle(
              fontSize: 17,
              color: glass.textSecondary,
            ),
          ),
        ],
      ).animate().fadeIn(duration: 600.ms, curve: Curves.easeInOutCubic)
          .slideY(begin: 0.3, end: 0, duration: 600.ms, curve: Curves.easeInOutCubic),
    );
  }
}

class _ButtonRow extends StatelessWidget {
  const _ButtonRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LiquidGlassButton(
          onPressed: () {},
          variant: LiquidGlassButtonVariant.primary,
          child: const Text('Primary Action'),
        ),
        const SizedBox(height: 12),
        LiquidGlassButton(
          onPressed: () {},
          variant: LiquidGlassButtonVariant.ghost,
          child: const Text('Ghost Action'),
        ),
        const SizedBox(height: 12),
        LiquidGlassButton(
          onPressed: () {},
          variant: LiquidGlassButtonVariant.danger,
          child: const Text('Decline'),
        ),
      ],
    );
  }
}
