import 'package:flutter/material.dart';
import '../../../core/theme/astromett_colors.dart';

class ChatInputField extends StatelessWidget {
  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSend,
    this.enabled = true,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend(),
            decoration: InputDecoration(
              hintText: enabled
                  ? 'Ask about astrology, compatibility, or how to use Astromett...'
                  : 'Daily AI message limit reached',
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: enabled ? onSend : null,
          style: IconButton.styleFrom(
            backgroundColor: c.brandPrimary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.auto_awesome_rounded),
        ),
      ],
    );
  }
}
