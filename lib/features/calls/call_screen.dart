import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/models/call_state.dart';
import '../../core/providers/call_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import 'incoming_call_screen.dart';
import 'active_call_screen.dart';

/// Main call screen — listens to call state and renders the appropriate
/// full-screen call UI (incoming, active, or ended).
class CallScreen extends ConsumerWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callNotifierProvider);

    return Scaffold(
      backgroundColor: context.glass.background,
      body: SafeArea(
        child: _buildCallUI(context, call),
      ),
    );
  }

  Widget _buildCallUI(BuildContext context, CallInfo call) {
    switch (call.state) {
      case CallState.ringing:
        return IncomingCallScreen(call: call);
      case CallState.active:
      case CallState.held:
        return ActiveCallScreen(call: call);
      case CallState.ended:
      case CallState.missed:
        return _CallEndedScreen(call: call);
      case CallState.connecting:
        return _ConnectingScreen(call: call);
      case CallState.idle:
        return const _IdleScreen();
    }
  }
}

/// Idle state — no call active.
class _IdleScreen extends StatelessWidget {
  const _IdleScreen();

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.phone_rounded, size: 80, color: Colors.white24),
          const SizedBox(height: 24),
          Text(
            'No Active Call',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: glass.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ready to make or receive calls',
            style: TextStyle(
              fontSize: 16,
              color: glass.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Connecting state — outgoing call being placed.
class _ConnectingScreen extends ConsumerWidget {
  final CallInfo call;
  const _ConnectingScreen({required this.call});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = context.glass;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.call_end_rounded, size: 72, color: Colors.white),
          const SizedBox(height: 24),
          Text(
            'Calling',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: glass.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            call.handle,
            style: TextStyle(
              fontSize: 20,
              color: glass.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          LiquidGlassButton(
            onPressed: () => ref.read(callNotifierProvider.notifier).hangup(),
            variant: LiquidGlassButtonVariant.danger,
            width: 260,
            height: 60,
            radius: 30,
            child: const Text('Cancel'),
          ).animate().fadeIn(duration: 400.ms, curve: Curves.easeInOutCubic),
        ],
      ),
    );
  }
}

/// Call ended / missed state screen.
class _CallEndedScreen extends ConsumerWidget {
  final CallInfo call;
  const _CallEndedScreen({required this.call});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = context.glass;
    final isMissed = call.state == CallState.missed;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMissed ? Icons.call_missed_rounded : Icons.call_end_rounded,
            size: 80,
            color: isMissed ? Colors.red.shade700 : Colors.white,
          ),
          const SizedBox(height: 24),
          Text(
            isMissed ? 'Missed Call' : 'Call Ended',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: glass.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            call.handle,
            style: TextStyle(
              fontSize: 20,
              color: glass.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          LiquidGlassButton(
            onPressed: () {
              // Return to idle — parent handles navigation
              // The call state is already ended/missed; navigate away
            },
            variant: LiquidGlassButtonVariant.ghost,
            width: 260,
            height: 60,
            radius: 30,
            child: const Text('Done'),
          ).animate().fadeIn(duration: 400.ms, curve: Curves.easeInOutCubic),
          const SizedBox(height: 16),
          if (isMissed)
            LiquidGlassButton(
              onPressed: () {},
              variant: LiquidGlassButtonVariant.primary,
              width: 260,
              height: 60,
              radius: 30,
              child: const Text('View Voicemail'),
            ).animate().fadeIn(duration: 600.ms, curve: Curves.easeInOutCubic),
        ],
      ),
    );
  }
}
