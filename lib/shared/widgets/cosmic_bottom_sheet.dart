import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/astromett_colors.dart';
import '../../core/theme/theme_provider.dart';

/// Standardized modal bottom sheet matching Light and Dark Astromett themes.
Future<T?> showCosmicBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
}) {
  final c = context.astroColors;
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: c.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            builder(ctx),
          ],
        ),
      ),
    ),
  );
}

/// Interactive appearance picker supporting System Default, Light, and Dark modes.
Future<void> showThemeSelectorSheet(BuildContext context) {
  return showCosmicBottomSheet<void>(
    context: context,
    title: 'Appearance & Theme',
    builder: (ctx) => const _ThemeSelectorContent(),
  );
}

class _ThemeSelectorContent extends ConsumerWidget {
  const _ThemeSelectorContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(themeModeProvider);
    final c = context.astroColors;

    return RadioGroup<ThemeMode>(
      groupValue: currentMode,
      onChanged: (mode) {
        if (mode != null) {
          ref.read(themeModeProvider.notifier).setThemeMode(mode);
          Navigator.of(context).pop();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile<ThemeMode>(
            value: ThemeMode.system,
            activeColor: c.brandPrimary,
            secondary: const Icon(Icons.brightness_auto_outlined),
            title: const Text('System Default'),
            subtitle: const Text('Follows your device appearance'),
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.light,
            activeColor: c.brandPrimary,
            secondary: const Icon(Icons.light_mode_outlined),
            title: const Text('Light Mode'),
            subtitle: const Text('Stitch pastel lavender & white theme'),
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.dark,
            activeColor: c.brandPrimary,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Mode'),
            subtitle: const Text('Deep cosmic twilight theme'),
          ),
        ],
      ),
    );
  }
}
