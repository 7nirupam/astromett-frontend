import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/cosmic_card.dart';
import '../providers/ai_chat_provider.dart';

class AiSuggestedQuestionsScreen extends ConsumerWidget {
  const AiSuggestedQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Suggested Questions')),
      body: AdaptiveContainer(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ListView.separated(
          itemCount: AiChatNotifier.suggestedQuestions.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final q = AiChatNotifier.suggestedQuestions[index];
            return CosmicCard(
              onTap: () {
                ref.read(aiChatProvider.notifier).askQuestion(q);
                context.pop();
              },
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    color: context.astroColors.brandPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(q)),
                  const Icon(Icons.send_rounded, size: 18),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AiSettingsScreen extends ConsumerWidget {
  const AiSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ai = ref.watch(aiChatProvider);
    final notifier = ref.read(aiChatProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Assistant Settings & Consent')),
      body: AdaptiveContainer(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ListView(
          children: [
            CosmicCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Guidance Style',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: ai.tone,
                    items: const [
                      DropdownMenuItem(
                        value: 'Warm & Analytical',
                        child: Text('Warm & Analytical'),
                      ),
                      DropdownMenuItem(
                        value: 'Traditional Vedic',
                        child: Text('Traditional Vedic'),
                      ),
                      DropdownMenuItem(
                        value: 'Concise Matchmaker',
                        child: Text('Concise Matchmaker'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.updateSettings(tone: v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            CosmicCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    value: ai.hasPersonalContextConsent,
                    title: const Text('Consent to use personal birth chart'),
                    subtitle: const Text(
                      'Required before Astromett AI reads your Zodiac & Nakshatra',
                    ),
                    onChanged: (v) =>
                        notifier.updateSettings(hasPersonalContextConsent: v),
                  ),
                  const Divider(),
                  SwitchListTile(
                    value: ai.saveHistory,
                    title: const Text('Save conversation history'),
                    onChanged: (v) => notifier.updateSettings(saveHistory: v),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Daily Usage Quota'),
                    subtitle: Text(
                      '${ai.dailyUsageCount} used of ${ai.dailyUsageLimit} messages today',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
