import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

/// Shared Stitch page header with optional purple back breadcrumb, editorial serif
/// page title, muted subtitle, and right-aligned pill actions.
class StitchPageHeader extends StatelessWidget {
  const StitchPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.backLabel,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final String? backLabel;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (backLabel != null && onBack != null) ...[
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chevron_left_rounded,
                    size: 16,
                    color: c.brandPrimary,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    backLabel!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: c.brandPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 440 && actions.length > 1;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.displaySmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: c.textSecondary),
                  ),
                ],
              ],
            );
            final actionWrap = Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: isNarrow ? WrapAlignment.start : WrapAlignment.end,
              children: actions,
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [titleBlock, const SizedBox(height: 10), actionWrap],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titleBlock),
                if (actions.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  actionWrap,
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
