import 'package:flutter/material.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/cosmic_badge.dart';
import '../models/ai_message_model.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final AiMessageModel message;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: isUser ? c.bubbleMe : c.bubblePeer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isUser ? c.bubbleMe : c.borderHighlight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser && message.isAiGenerated) ...[
              CosmicBadge(
                label: 'AI-Generated Guidance',
                icon: Icons.auto_awesome_rounded,
                color: c.brandAccentSoft,
              ),
              const SizedBox(height: 8),
            ],
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? c.bubbleMeText : c.bubblePeerText,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              Formatters.time12h(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: isUser ? Colors.white70 : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
