import '../../core/providers/call_providers.dart';
import '../../core/providers/call_providers.dart';
import '../../core/providers/call_providers.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/call_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../calls/call_screen.dart';

/// Full-screen incoming call UI with Liquid Glass aesthetic.
/// Mirrors iOS incoming call screen: blur background, large caller info,
/// floating accept/decline glass controls.
class IncomingCallScreen extends ConsumerStatefulWidget {
  final CallInfo call;
  const IncomingCallScreen({super.key, required this.call});

  @override
  ConsumerState<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends ConsumerState<IncomingCallScreen> {
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    // Animate entrance after first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _animating = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final call = widget.call;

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
              glass.background.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Caller avatar + name — large iOS-style typography
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Liquid Glass avatar circle
                    LiquidGlassCard(
                      shape: BoxShape.circle,
                      radius: 75,
                      
                      height: 150,
                      child: ClipOval(
                        child: (call.callerPhotoUrl != null &&
                                call.callerPhotoUrl!.isNotEmpty)
                            ? Image.network(
                                call.callerPhotoUrl!,
                                fit: BoxFit.cover,
                                
                                height: 150,
                                errorBuilder: (_, __, ___) =>
                                    const _AvatarPlaceholder(),
                              )
                            : const _AvatarPlaceholder(),
                      ),
                    ).animate().scale(
                      delay: 200.ms,
                      curve: Curves.easeInOutCubic,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      call.callerName ?? call.handle,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: glass.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ).animate().fadeIn(delay: 400.ms, curve: Curves.easeInOutCubic),
                    const SizedBox(height: 8),
                    Text(
                      'Incoming Call',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: glass.textSecondary,
                      ),
                    ).animate().fadeIn(delay: 600.ms, curve: Curves.easeInOutCubic),
                  ],
                ),
              ),

              // Call duration / status
              const SizedBox(height: 20),
              Text(
                'Ringing…',
                style: TextStyle(
                  fontSize: 17,
                  color: glass.textSecondary,
                ),
              ).animate().fadeIn(delay: 800.ms, curve: Curves.easeInOutCubic),

              // Glass control buttons
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Decline (left) / Accept (right) — iOS layout
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Decline — danger glass
                        LiquidGlassButton(
                          onPressed: () =>
                              ref.read(callNotifierProvider.notifier).decline(),
                          variant: LiquidGlassButtonVariant.danger,
                          width: 78,
                          height: 78,
                          radius: 39,
                          padding: EdgeInsets.zero,
                          child: const Icon(Icons.call_end_rounded,
                              color: Colors.white, size: 30),
                        )
                            .animate()
                            .scale(delay: 900.ms, curve: Curves.easeInOutCubic),
                        const SizedBox(width: 24),
                        // Accept — primary glass
                        LiquidGlassButton(
                          onPressed: () =>
                              ref.read(callNotifierProvider.notifier).answer(),
                          variant: LiquidGlassButtonVariant.primary,
                          width: 78,
                          height: 78,
                          radius: 39,
                          padding: EdgeInsets.zero,
                          child: const Icon(Icons.call_rounded,
                              color: Colors.white, size: 30),
                        )
                            .animate()
                            .scale(delay: 1000.ms, curve: Curves.easeInOutCubic),
                      ],
                    ),
                    const SizedBox(height: 40),
                    // SMS fallback / Remind me
                    LiquidGlassButton(
                      onPressed: () {},
                      variant: LiquidGlassButtonVariant.ghost,
                      width: 220,
                      height: 52,
                      radius: 26,
                      child: const Text('Message'),
                    ).animate().fadeIn(delay: 1100.ms, curve: Curves.easeInOutCubic),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder avatar when no photo is available.
class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return Container(
      color: glass.accent.withOpacity(0.2),
      child: const Icon(Icons.person_rounded, size: 64, color: Colors.white),
    );
  }
}
