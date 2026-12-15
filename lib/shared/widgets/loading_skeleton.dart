import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';
import 'cosmic_card.dart';

/// Clean static skeleton box for loading placeholders without decorative animation.
class CosmicSkeleton extends StatelessWidget {
  const CosmicSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppSpacing.radiusSm,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.astroColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class ProfileCardSkeleton extends StatelessWidget {
  const ProfileCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const CosmicCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CosmicSkeleton(width: 52, height: 52, radius: 26),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CosmicSkeleton(width: 140, height: 16),
                    SizedBox(height: 6),
                    CosmicSkeleton(width: 110, height: 12),
                  ],
                ),
              ),
              CosmicSkeleton(width: 48, height: 48, radius: 24),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          CosmicSkeleton(height: 12),
          SizedBox(height: 6),
          CosmicSkeleton(width: 210, height: 12),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: CosmicSkeleton(height: 38)),
              SizedBox(width: AppSpacing.xs),
              Expanded(child: CosmicSkeleton(height: 38)),
            ],
          ),
        ],
      ),
    );
  }
}

class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const CosmicCard(
      child: Row(
        children: [
          CosmicSkeleton(width: 44, height: 44, radius: 22),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CosmicSkeleton(width: 150, height: 14),
                SizedBox(height: 6),
                CosmicSkeleton(width: 220, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
