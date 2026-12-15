import 'package:flutter/material.dart';
import 'editorial_tokens.dart';

/// Sticky contextual header matching the Stitch Unified Superapp bars
/// (`astromett_profile_settings.html`, `astromett_profile_compatibility.html`,
/// `astromett_birth_rashi_setup.html`): 36x36 circular back button on the left,
/// Playfair `headlineSm` centered title (or custom title widget), and optional
/// right trailing action.
class EditorialContextualHeader extends StatelessWidget {
  const EditorialContextualHeader({
    super.key,
    required this.tokens,
    required this.onBack,
    this.title,
    this.titleWidget,
    this.trailing,
    this.backTooltip = 'Back',
    this.horizontalPadding = 16,
  });

  final EditorialTokens tokens;
  final VoidCallback onBack;
  final String? title;
  final Widget? titleWidget;
  final Widget? trailing;
  final String backTooltip;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(bottom: BorderSide(color: tokens.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 12,
          ),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: backTooltip,
                child: Material(
                  color: tokens.surface,
                  shape: CircleBorder(
                    side: BorderSide(color: tokens.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onBack,
                    hoverColor: tokens.softSurface,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Tooltip(
                        message: backTooltip,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: tokens.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Center(
                  child:
                      titleWidget ??
                      Text(
                        title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.headlineSm(),
                      ),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: trailing ?? const SizedBox(width: 36),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
