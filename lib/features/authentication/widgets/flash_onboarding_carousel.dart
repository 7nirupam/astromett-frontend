import 'package:flutter/material.dart';
import '../../../shared/widgets/astromett_logo.dart';
import '../../../shared/widgets/editorial_tokens.dart';

class FlashOnboardingSlide {
  const FlashOnboardingSlide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
}

/// 3-slide Flash Onboarding showcase reproducing `astromett_splash_onboarding.html`
/// using Unified `EditorialTokens` across Light & Dark themes.
class FlashOnboardingCarousel extends StatefulWidget {
  const FlashOnboardingCarousel({
    super.key,
    required this.tokens,
    this.compact = false,
    this.onSkipIntro,
  });

  final EditorialTokens tokens;
  final bool compact;
  final VoidCallback? onSkipIntro;

  static const List<FlashOnboardingSlide> slides = [
    FlashOnboardingSlide(
      eyebrow: 'Find Your Forever',
      title: 'Meaningful connections, guided by the stars',
      description:
          'Discover compatible partners through Vedic & Western insights, consult trusted astrologers, and shop curated spiritual essentials.',
      icon: Icons.auto_awesome_outlined,
    ),
    FlashOnboardingSlide(
      eyebrow: 'Compatibility Insights',
      title: 'Four dimensions of alignment',
      description:
          'Explore Emotional, Intellectual, Physical, and Spiritual resonance—framed as thoughtful insights, never rigid predictions.',
      icon: Icons.favorite_outline_rounded,
    ),
    FlashOnboardingSlide(
      eyebrow: 'Wallet & Curated Store',
      title: 'Seamless INR wallet & reward tokens',
      description:
          'Manage consultation bookings, earn non-withdrawable Reward Tokens on referrals, and shop crystals & journals in one calm place.',
      icon: Icons.account_balance_wallet_outlined,
    ),
  ];

  @override
  State<FlashOnboardingCarousel> createState() =>
      _FlashOnboardingCarouselState();
}

class _FlashOnboardingCarouselState extends State<FlashOnboardingCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final slide = FlashOnboardingCarousel.slides[_index];

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: EdgeInsets.all(widget.compact ? 18 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const AstromettLogo(size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Astromett',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.headlineSm(t.primary),
                ),
              ),
              if (widget.onSkipIntro != null)
                TextButton(
                  onPressed: widget.onSkipIntro,
                  style: TextButton.styleFrom(
                    foregroundColor: t.secondary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                  ),
                  child: const Text('Skip intro'),
                ),
            ],
          ),
          SizedBox(height: widget.compact ? 14 : 20),
          Container(
            width: widget.compact ? 56 : 72,
            height: widget.compact ? 56 : 72,
            decoration: BoxDecoration(
              color: t.primaryContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.outlineVariant),
            ),
            child: Icon(
              slide.icon,
              size: widget.compact ? 28 : 34,
              color: t.primary,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: t.secondaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(slide.eyebrow, style: t.labelMd(t.secondary)),
          ),
          const SizedBox(height: 10),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: widget.compact ? t.headlineMd() : t.headlineLg(),
          ),
          const SizedBox(height: 8),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: t.bodyMd(t.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < FlashOnboardingCarousel.slides.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    button: true,
                    label: 'Slide ${i + 1}',
                    child: InkWell(
                      onTap: () => setState(() => _index = i),
                      borderRadius: BorderRadius.circular(999),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: _index == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _index == i ? t.primary : t.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
