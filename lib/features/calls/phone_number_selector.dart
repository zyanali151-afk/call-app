import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:call_app/core/theme/app_theme.dart';
import 'package:call_app/core/widgets/widgets.dart';

/// Phone number selector sheet for choosing a contact or entering a number.
class PhoneNumberSelector extends ConsumerWidget {
  final String? initialNumber;
  final ValueChanged<String>? onSelected;
  final VoidCallback? onCancel;

  const PhoneNumberSelector({
    super.key,
    this.initialNumber,
    this.onSelected,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = context.glass;

    final controller = TextEditingController(text: initialNumber);

    return Container(
      decoration: BoxDecoration(
        color: glass.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            LiquidGlassButton(
              onPressed: () {
                onCancel?.call();
                Navigator.of(context).maybePop();
              },
              variant: LiquidGlassButtonVariant.ghost,
              width: 40,
              height: 40,
              radius: 20,
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 20),

            // Phone number field
            LiquidGlassCard(
              radius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter phone number',
                  border: InputBorder.none,
                  fillColor: glass.glassOverlay.withOpacity(0.2),
                ),
                style: TextStyle(color: glass.textPrimary, fontSize: 18),
              ),
            ),
            const SizedBox(height: 24),

            // Call button
            LiquidGlassButton(
              onPressed: () {
                onSelected?.call(controller.text);
                Navigator.of(context).maybePop();
              },
              variant: LiquidGlassButtonVariant.primary,
              width: double.infinity,
              height: 56,
              radius: 28,
              child: const Text('Call', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ).animate().fadeIn(delay: 300.ms, curve: Curves.easeInOutCubic),

            const SizedBox(height: 16),

            // Contacts list (mock)
            Text(
              'Recent Contacts',
              style: TextStyle(
                fontSize: 14,
                color: glass.textSecondary,
              ),
            ).animate().fadeIn(delay: 500.ms, curve: Curves.easeInOutCubic),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: const [
                _ContactItem(name: 'Mom', number: '+1 (555) 123-4567'),
                _ContactItem(name: 'Dialer', number: '+1 (555) 123-4567'),
                _ContactItem(name: 'Work', number: '+1 (555) 123-4567'),
              ],
            ).animate().fadeIn(delay: 700.ms, curve: Curves.easeInOutCubic),
          ],
        ),
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final String name;
  final String number;

  const _ContactItem({required this.name, required this.number});

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return LiquidGlassContainer(
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 16, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 13,
                color: glass.textPrimary,
              ),
            ),
          ),
          Text(
            number,
            style: TextStyle(
              fontSize: 11,
              color: glass.textSecondary,
              fontFamily: 'monospace',
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: () {
              // Handle select
            },
            child: const Icon(Icons.check_circle, color: Colors.white, size: 16),
          ),
        ],
      ),
    );
  }
}
