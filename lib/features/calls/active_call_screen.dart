import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/call_state.dart';
import '../../core/providers/call_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';

/// Active call UI — full-screen Liquid Glass with floating call controls:
/// Mute, Speaker, Keypad, Hold, and End Call.
class ActiveCallScreen extends ConsumerStatefulWidget {
  final CallInfo call;
  const ActiveCallScreen({super.key, required this.call});

  @override
  ConsumerState<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends ConsumerState<ActiveCallScreen> {
  bool _showKeypad = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final call = widget.call;
    final elapsed = call.connectedAt != null
        ? (DateTime.now().millisecondsSinceEpoch - call.connectedAt!) ~/ 1000
        : 0;

    return Scaffold(
      backgroundColor: glass.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              glass.background,
              glass.background.withOpacity(0.85),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 50),

              // Caller info
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LiquidGlassCard(
                      shape: BoxShape.circle,
                      radius: 60,
                      width: 120,
                      height: 120,
                      child: ClipOval(
                        child: (call.callerPhotoUrl != null &&
                                call.callerPhotoUrl!.isNotEmpty)
                            ? Image.network(
                                call.callerPhotoUrl!,
                                fit: BoxFit.cover,
                                width: 120,
                                height: 120,
                                errorBuilder: (_, __, ___) =>
                                    const _ActiveAvatarPlaceholder(),
                              )
                            : const _ActiveAvatarPlaceholder(),
                      ),
                    ).animate().scale(delay: 100.ms, curve: Curves.easeInOutCubic),
                    const SizedBox(height: 20),
                    Text(
                      call.callerName ?? call.handle,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: glass.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ).animate().fadeIn(delay: 300.ms, curve: Curves.easeInOutCubic),
                    const SizedBox(height: 6),
                    Text(
                      call.isOnHold ? 'On Hold' : 'Active Call',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: call.isOnHold
                            ? context.glass.error
                            : glass.textSecondary,
                      ),
                    ).animate().fadeIn(delay: 500.ms, curve: Curves.easeInOutCubic),
                    const SizedBox(height: 12),
                    Text(
                      _formatDuration(elapsed),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: glass.textPrimary,
                        letterSpacing: -1,
                        fontFamily: 'SFProDisplay',
                      ),
                    ).animate().fadeIn(delay: 700.ms, curve: Curves.easeInOutCubic),
                  ],
                ),
              ),

              // Controls
              Expanded(
                flex: 2,
                child: _showKeypad ? _buildKeypad(glass) : _buildControls(glass, call),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControls(LiquidGlassTheme glass, CallInfo call) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mute
            _glassControlButton(
              icon: call.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
              label: 'Mute',
              onPressed: () =>
                  ref.read(callNotifierProvider.notifier).toggleMute(),
            ),
            const SizedBox(width: 40),
            // Speaker
            _glassControlButton(
              icon: call.isSpeakerOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              label: 'Speaker',
              onPressed: () =>
                  ref.read(callNotifierProvider.notifier).toggleSpeaker(),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Hold
            _glassControlButton(
              icon: call.isOnHold ? Icons.lock_open : Icons.pause,
              label: call.isOnHold ? 'Unhold' : 'Hold',
              onPressed: () =>
                  ref.read(callNotifierProvider.notifier).toggleHold(),
            ),
            const SizedBox(width: 40),
            // Keypad toggle
            _glassControlButton(
              icon: _showKeypad ? Icons.keyboard_rounded : Icons.dialpad_rounded,
              label: 'Keypad',
              onPressed: () => setState(() => _showKeypad = !_showKeypad),
            ),
          ],
        ),
        const SizedBox(height: 48),
        // End call — large danger button at bottom
        LiquidGlassButton(
          onPressed: () =>
              ref.read(callNotifierProvider.notifier).hangup(),
          variant: LiquidGlassButtonVariant.danger,
          width: 280,
          height: 64,
          radius: 32,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.call_end_rounded, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Text('End Call', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
        ).animate().scale(delay: 900.ms, curve: Curves.easeInOutCubic),
      ],
    );
  }

  Widget _glassControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LiquidGlassContainer(
          width: 80,
          height: 80,
          radius: 40,
          padding: EdgeInsets.zero,
          onTap: onPressed,
          child: Center(
            child: Icon(icon, color: Colors.white, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildKeypad(LiquidGlassTheme glass) {
    final digits = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Column(
      children: [
        // Display
        LiquidGlassCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: glass.textPrimary,
                  ),
                ),
              ),
              LiquidGlassButton(
                onPressed: () {},
                variant: LiquidGlassButtonVariant.ghost,
                width: 56,
                height: 40,
                radius: 20,
                child: const Icon(Icons.backspace_rounded,
                    color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final row = index ~/ 3;
              final col = index % 3;
              final digit = digits[row][col];
              return LiquidGlassButton(
                onPressed: () {},
                variant: LiquidGlassButtonVariant.ghost,
                width: double.infinity,
                height: double.infinity,
                radius: 16,
                child: Center(
                  child: Text(
                    digit,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        LiquidGlassButton(
          onPressed: () => setState(() => _showKeypad = false),
          variant: LiquidGlassButtonVariant.ghost,
          width: 220,
          height: 52,
          radius: 26,
          child: const Text('Hide Keypad'),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _ActiveAvatarPlaceholder extends StatelessWidget {
  const _ActiveAvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Container(
      color: glass.accent.withOpacity(0.2),
      child: const Icon(Icons.person_rounded, size: 56, color: Colors.white),
    );
  }
}
