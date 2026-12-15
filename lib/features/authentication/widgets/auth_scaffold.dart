import 'package:flutter/material.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/astromett_logo.dart';
import '../../../shared/widgets/cosmic_bottom_sheet.dart';
import '../../../shared/widgets/editorial_tokens.dart';

/// Shared Editorial responsive shell for authentication & Flash Onboarding screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.leadingHero,
    this.maxWidth = 460,
    this.showBack = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? leadingHero;
  final double maxWidth;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final isDesktop = Responsive.isDesktop(context);

    final authCard = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: t.headlineLg()),
          const SizedBox(height: 6),
          Text(subtitle, style: t.bodyMd(t.onSurfaceVariant)),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );

    return Scaffold(
      backgroundColor: t.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: showBack,
        title: showBack
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AstromettLogo(size: 26),
                  const SizedBox(width: 8),
                  Text('Astromett', style: t.headlineSm(t.primary)),
                ],
              ),
        actions: [
          IconButton(
            tooltip: 'Appearance & Theme',
            onPressed: () => showThemeSelectorSheet(context),
            icon: Icon(
              t.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: t.onSurface,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (isDesktop && leadingHero != null) ? 980 : maxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (leadingHero != null && isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: leadingHero!),
                        const SizedBox(width: 28),
                        Expanded(flex: 5, child: authCard),
                      ],
                    )
                  else ...[
                    authCard,
                    if (leadingHero != null) ...[
                      const SizedBox(height: 16),
                      leadingHero!,
                    ],
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'By continuing, you agree to Astromett\'s Terms & Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: t.bodySm(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
