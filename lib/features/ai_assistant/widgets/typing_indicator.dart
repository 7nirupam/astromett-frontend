import 'package:flutter/material.dart';
import '../../../core/theme/astromett_colors.dart';

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({
    super.key,
    this.label = 'Astromett AI is thinking...',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.brandPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: c.brandPrimary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
