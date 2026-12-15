import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

enum CosmicTabStyle { segmented, underline }

/// Reusable segmented pill or underline tab bar matching Stitch screens.
class CosmicTabBar extends StatelessWidget {
  const CosmicTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.style = CosmicTabStyle.segmented,
    this.isScrollable = false,
  });

  final List<String> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;
  final CosmicTabStyle style;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;

    if (style == CosmicTabStyle.underline) {
      return Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.borderSubtle)),
        ),
        child: TabBar(
          controller: controller,
          onTap: onTap,
          isScrollable: isScrollable,
          tabAlignment: isScrollable ? TabAlignment.start : null,
          dividerColor: Colors.transparent,
          indicatorColor: c.brandPrimary,
          indicatorWeight: 2,
          labelColor: c.brandPrimary,
          unselectedLabelColor: c.textSecondary,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: tabs.map((t) => Tab(height: 38, text: t)).toList(),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: c.borderSubtle),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        isScrollable: isScrollable,
        tabAlignment: isScrollable ? TabAlignment.start : null,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: c.textSecondary,
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        indicator: BoxDecoration(
          color: c.brandPrimary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        tabs: tabs.map((t) => Tab(height: 32, text: t)).toList(),
      ),
    );
  }
}
