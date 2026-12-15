import 'package:flutter/material.dart';
import '../../../shared/widgets/editorial_tokens.dart';

/// Quick toggles card from `astromett_profile_settings.html` ("Preferences &
/// privacy"), connected directly to real Riverpod notification & privacy state.
class ProfileQuickPreferencesCard extends StatelessWidget {
  const ProfileQuickPreferencesCard({
    super.key,
    required this.tokens,
    required this.dailyHoroscopeAlerts,
    required this.hideExactBirthTime,
    required this.onDailyHoroscopeChanged,
    required this.onHideBirthTimeChanged,
  });

  final EditorialTokens tokens;
  final bool dailyHoroscopeAlerts;
  final bool hideExactBirthTime;
  final ValueChanged<bool> onDailyHoroscopeChanged;
  final ValueChanged<bool> onHideBirthTimeChanged;

  @override
  Widget build(BuildContext context) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preferences & privacy', style: tokens.titleMd()),
          const SizedBox(height: 12),
          _QuickToggleRow(
            tokens: tokens,
            label: 'Daily horoscope alerts',
            subtitle: 'Morning Rashi & compatibility insights',
            value: dailyHoroscopeAlerts,
            onChanged: onDailyHoroscopeChanged,
          ),
          Divider(height: 20, thickness: 1, color: tokens.outlineVariant),
          _QuickToggleRow(
            tokens: tokens,
            label: 'Hide exact birth time on profile',
            subtitle: 'Used only for compatibility math, never shown publicly',
            value: hideExactBirthTime,
            onChanged: onHideBirthTimeChanged,
          ),
        ],
      ),
    );
  }
}

class _QuickToggleRow extends StatelessWidget {
  const _QuickToggleRow({
    required this.tokens,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final EditorialTokens tokens;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: tokens.bodyLg()),
                  const SizedBox(height: 2),
                  Text(subtitle, style: tokens.bodySm()),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: tokens.onPrimary,
              activeTrackColor: tokens.primary,
              inactiveThumbColor: tokens.onSurfaceVariant,
              inactiveTrackColor: tokens.surfaceContainer,
              trackOutlineColor: WidgetStatePropertyAll(tokens.outlineVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Divided navigation list linking to existing secondary Profile, Privacy,
/// Notification, Account, Follow Requests, and optional Admin settings routes.
class ProfileSettingsMenuCard extends StatelessWidget {
  const ProfileSettingsMenuCard({
    super.key,
    required this.tokens,
    required this.items,
  });

  final EditorialTokens tokens;
  final List<ProfileSettingsMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: tokens.outlineVariant),
            InkWell(
              onTap: items[i].onTap,
              hoverColor: tokens.softSurface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(items[i].title, style: tokens.titleMd()),
                          const SizedBox(height: 2),
                          Text(
                            items[i].subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: tokens.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

@immutable
class ProfileSettingsMenuItem {
  const ProfileSettingsMenuItem({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

/// Full-width pill Sign Out button matching `astromett_profile_settings.html`.
class ProfileSignOutButton extends StatelessWidget {
  const ProfileSignOutButton({
    super.key,
    required this.tokens,
    required this.onPressed,
  });

  final EditorialTokens tokens;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.errorContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          child: Center(
            child: Text(
              'Sign Out',
              style: tokens.labelLg(tokens.onErrorContainer),
            ),
          ),
        ),
      ),
    );
  }
}
