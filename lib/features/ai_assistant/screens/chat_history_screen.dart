import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/cosmic_card.dart';
import '../providers/ai_chat_provider.dart';

class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ai = ref.watch(aiChatProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('AI Conversation History')),
      body: AdaptiveContainer(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ListView.separated(
          itemCount: ai.sessions.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final s = ai.sessions[index];
            final active = s.id == ai.activeSessionId;
            return CosmicCard(
              highlightGold: active,
              onTap: () {
                ref.read(aiChatProvider.notifier).selectSession(s.id);
                context.pop();
              },
              child: Row(
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    color: context.astroColors.brandPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${s.messages.length} messages · ${Formatters.relativeTime(s.updatedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
