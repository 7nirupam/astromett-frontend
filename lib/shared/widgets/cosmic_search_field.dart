import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';

/// Clean white bordered search field matching Stitch listing & filter headers.
class CosmicSearchField extends StatelessWidget {
  const CosmicSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.trailing,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(color: c.textPrimary, fontSize: 13.5),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(Icons.search_rounded, size: 18, color: c.textMuted),
        suffixIcon: trailing,
        filled: true,
        fillColor: c.card.withValues(alpha: context.isDarkMode ? 0.90 : 0.86),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: c.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: c.borderSubtle),
        ),
      ),
    );
  }
}
