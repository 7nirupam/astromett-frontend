import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/cosmic_badge.dart';
import '../../../shared/widgets/cosmic_button.dart';
import '../../../shared/widgets/cosmic_card.dart';
import '../../../shared/widgets/cosmic_search_field.dart';
import '../../../shared/widgets/stitch_header.dart';
import '../providers/ai_chat_provider.dart';
import '../widgets/chat_input_field.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key, this.initialPrompt});

  final String? initialPrompt;

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _controller = TextEditingController();
  final _historySearchController = TextEditingController();
  String _historyQuery = '';

  @override
  void initState() {
    super.initState();
    final seed = widget.initialPrompt?.trim() ?? '';
    if (seed.isNotEmpty) {
      _controller.text = seed;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _historySearchController.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = preset ?? _controller.text;
    if (text.trim().isEmpty) return;
    if (preset == null) _controller.clear();
    await ref.read(aiChatProvider.notifier).askQuestion(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final ai = ref.watch(aiChatProvider);
    final session = ai.activeSession;
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    final filteredSessions = ai.sessions.where((s) {
      if (_historyQuery.isEmpty) return true;
      final q = _historyQuery.toLowerCase();
      return s.title.toLowerCase().contains(q) ||
          s.messages.any((m) => m.text.toLowerCase().contains(q));
    }).toList();

    final isWelcomeOnly = session.messages.length <= 1;

    final historySidebar = Container(
      width: 280,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: c.borderSubtle)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CosmicButton(
                  label: 'New conversation',
                  icon: Icons.add_rounded,
                  expand: true,
                  onPressed: () =>
                      ref.read(aiChatProvider.notifier).startNewSession(),
                ),
                const SizedBox(height: AppSpacing.sm),
                CosmicSearchField(
                  controller: _historySearchController,
                  hint: 'Search history...',
                  onChanged: (v) => setState(() => _historyQuery = v.trim()),
                  trailing: _historyQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _historySearchController.clear();
                            setState(() => _historyQuery = '');
                          },
                        )
                      : null,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    'Today',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                for (final item in filteredSessions) ...[
                  const SizedBox(height: 4),
                  Material(
                    color: item.id == session.id
                        ? c.cardElevated
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      onTap: () => ref
                          .read(aiChatProvider.notifier)
                          .selectSession(item.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: item.id == session.id
                                        ? c.brandPrimary
                                        : c.textPrimary,
                                    fontWeight: item.id == session.id
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.messages.length} msgs · ${Formatters.time12h(item.updatedAt)}',
                              style: AppTypography.monoSm(
                                c,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: CosmicButton(
              label: 'Assistant Settings',
              icon: Icons.tune_rounded,
              variant: CosmicButtonVariant.secondary,
              expand: true,
              compact: true,
              onPressed: () => context.go(RoutePaths.aiSettings),
            ),
          ),
        ],
      ),
    );

    final chatRightSurface = Container(
      color: c.scaffoldBg.withValues(alpha: context.isDarkMode ? 0.5 : 0.72),
      child: Column(
        children: [
          if (!ai.hasPersonalContextConsent)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: CosmicCard(
                warm: true,
                radius: AppSpacing.radiusSm,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: c.brandPrimary,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Use your birth details to personalise this answer?',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Personal chart context is off by default for your privacy.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    CosmicButton(
                      label: 'Allow',
                      compact: true,
                      onPressed: () => ref
                          .read(aiChatProvider.notifier)
                          .updateSettings(hasPersonalContextConsent: true),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: isWelcomeOnly
                ? Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(
                        isMobile ? AppSpacing.md : AppSpacing.xl,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 576),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: c.cardElevated,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                size: 28,
                                color: c.brandPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Ask the Astromett assistant',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Ask questions about Vedic compatibility, zodiac signs, and Ashtakoota factors. You can also get quick help with private messaging, filters, and consultations.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: c.textSecondary),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Responses are AI-generated guidance, not guaranteed predictions.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final q
                                    in AiChatNotifier.suggestedQuestions)
                                  Material(
                                    color: c.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusSm,
                                      ),
                                      side: BorderSide(color: c.borderSubtle),
                                    ),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusSm,
                                      ),
                                      onTap: () => _send(q),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.md,
                                          vertical: AppSpacing.xs + 2,
                                        ),
                                        child: Text(
                                          q,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(color: c.textPrimary),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.sm,
                          AppSpacing.md,
                          0,
                        ),
                        child: SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: AiChatNotifier.suggestedQuestions.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final q =
                                  AiChatNotifier.suggestedQuestions[index];
                              return ActionChip(
                                label: Text(q, overflow: TextOverflow.ellipsis),
                                onPressed: () => _send(q),
                              );
                            },
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount:
                              session.messages.length + (ai.isTyping ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= session.messages.length) {
                              return const TypingIndicator();
                            }
                            return MessageBubble(
                              message: session.messages[index],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.94),
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChatInputField(
                  controller: _controller,
                  enabled: ai.remainingQuota > 0,
                  onSend: () => _send(),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CosmicBadge(
                        label:
                            'AI responses are interpretive guidance, not guaranteed facts.',
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${ai.remainingQuota} of ${ai.dailyUsageLimit} questions left today',
                      style: AppTypography.monoSm(c, color: c.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (!isDesktop) {
      return Padding(
        padding: EdgeInsets.all(isMobile ? AppSpacing.sm : AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StitchPageHeader(
              title: 'AI Assistant',
              subtitle: 'Astrology guidance and help using Astromett',
              actions: [
                CosmicButton(
                  label: 'History',
                  icon: Icons.history_rounded,
                  variant: CosmicButtonVariant.secondary,
                  compact: true,
                  onPressed: () => context.go(RoutePaths.aiHistory),
                ),
                CosmicButton(
                  label: 'New',
                  icon: Icons.add_rounded,
                  compact: true,
                  onPressed: () =>
                      ref.read(aiChatProvider.notifier).startNewSession(),
                ),
                IconButton(
                  tooltip: 'Assistant Settings',
                  onPressed: () => context.go(RoutePaths.aiSettings),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: CosmicCard(
                padding: EdgeInsets.zero,
                child: chatRightSurface,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StitchPageHeader(
            title: 'AI Assistant',
            subtitle: 'Astrology guidance and help using Astromett',
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: CosmicCard(
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  historySidebar,
                  Expanded(child: chatRightSurface),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
