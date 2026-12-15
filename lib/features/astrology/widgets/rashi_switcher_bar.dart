import 'package:flutter/material.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../profile/widgets/rashi_metadata.dart';

/// Horizontally scrollable Rashi switcher bar matching
/// `astromett_horoscope_celestial_pass.html`, ordering the authenticated
/// user's own Rashi first with `(Yours)`.
class RashiSwitcherBar extends StatelessWidget {
  const RashiSwitcherBar({
    super.key,
    required this.tokens,
    required this.userRashiSanskrit,
    required this.selectedRashiSanskrit,
    required this.onSelect,
  });

  final EditorialTokens tokens;
  final String userRashiSanskrit;
  final String selectedRashiSanskrit;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final userRashi = RashiMetadata.sanskritFor(userRashiSanskrit);
    final ordered = [
      RashiMetadata.findByAny(userRashi),
      for (final item in RashiMetadata.all)
        if (item.sanskrit != userRashi) item,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          for (var i = 0; i < ordered.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Builder(
              builder: (context) {
                final item = ordered[i];
                final isUser = item.sanskrit == userRashi;
                final selected = item.sanskrit == selectedRashiSanskrit;
                final label = isUser
                    ? '${item.sanskrit} (Yours)'
                    : item.sanskrit;
                return Material(
                  color: selected ? tokens.primary : tokens.surface,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: selected
                          ? tokens.primary
                          : tokens.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelect(item.sanskrit),
                    hoverColor:
                        selected ? tokens.secondary : tokens.softSurface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      child: Text(
                        label,
                        style: tokens.labelMd(
                          selected ? tokens.onPrimary : tokens.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
