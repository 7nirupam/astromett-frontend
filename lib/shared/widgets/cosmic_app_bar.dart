import 'package:flutter/material.dart';
import '../../core/theme/astromett_colors.dart';

/// Reusable PhonePe-clean app bar supporting Light and Dark themes.
class CosmicAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CosmicAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    return AppBar(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      leading: leading,
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: c.borderSubtle),
      ),
      title: subtitle == null
          ? Text(title)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
    );
  }
}
