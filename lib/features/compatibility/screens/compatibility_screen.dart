import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../services/compatibility_service.dart';
import '../widgets/compatibility_insights_card.dart';

class CompatibilityScreen extends ConsumerWidget {
  const CompatibilityScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final report = ref.watch(compatibilityReportProvider(userId));
    final isMobile = Responsive.isMobile(context);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.discover);
      }
    }

    if (report == null) {
      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back',
              onBack: goBack,
              title: 'Cosmic Compatibility',
              horizontalPadding: isMobile ? 16 : 24,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_outlined,
                            size: 32,
                            color: t.secondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Complete your profile to explore compatibility.',
                            textAlign: TextAlign.center,
                            style: t.headlineSm(),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Compatibility metrics require both your profile and a selected member profile.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: () => context.go(RoutePaths.discover),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: t.onPrimary,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Browse Profiles'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back',
            onBack: goBack,
            title: 'Compatibility · ${report.targetName}',
            horizontalPadding: isMobile ? 16 : 24,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                20,
                isMobile ? 16 : 24,
                28,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CompatibilityInsightsCard(
                        tokens: t,
                        report: report,
                        initiallyExpandedDetails: true,
                      ),
                      const SizedBox(height: 16),
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Key Strengths', style: t.titleMd()),
                            const SizedBox(height: 8),
                            for (final s in report.strengths)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                      color: t.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(s, style: t.bodyLg()),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 14),
                            Text('Possible Differences', style: t.titleMd()),
                            const SizedBox(height: 8),
                            for (final note in report.mindfulNotes)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.balance_outlined,
                                      size: 16,
                                      color: t.secondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(note, style: t.bodyMd()),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 12),
                            Text(
                              report.manglikNote,
                              style: t.bodySm(t.secondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      KundaliConsultPromptCard(tokens: t),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
