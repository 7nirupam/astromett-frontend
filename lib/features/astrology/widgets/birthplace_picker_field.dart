import 'package:flutter/material.dart';
import '../../../models/birth_details.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../engine/birthplace_resolver.dart';

/// Reusable birthplace search & disambiguation widget shared across Birth
/// Rashi Setup, Edit Profile, Inline Birth Details editor, and Kundali settings.
class BirthplacePickerField extends StatefulWidget {
  final TextEditingController controller;
  final BirthplaceCandidate? selectedCandidate;
  final ValueChanged<BirthplaceCandidate?> onCandidateSelected;
  final VoidCallback? onTextChanged;
  final String label;
  final String hintText;

  const BirthplacePickerField({
    super.key,
    required this.controller,
    required this.selectedCandidate,
    required this.onCandidateSelected,
    this.onTextChanged,
    this.label = 'Birthplace (City, State, Country)',
    this.hintText = 'e.g. Pune, Maharashtra, India',
  });

  @override
  State<BirthplacePickerField> createState() => _BirthplacePickerFieldState();
}

class _BirthplacePickerFieldState extends State<BirthplacePickerField> {
  List<BirthplaceCandidate> _suggestions = const [];
  bool _showSuggestions = false;

  void _refreshSuggestions(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      setState(() {
        _suggestions = const [];
        _showSuggestions = false;
      });
      return;
    }
    final found = BirthplaceResolver.searchCandidates(trimmed, limit: 6);
    setState(() {
      _suggestions = found;
      _showSuggestions = found.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final res = BirthplaceResolver.resolve(
      BirthDetails(
        dateOfBirth: DateTime(2000, 1, 1),
        timeOfBirth: '12:00',
        placeOfBirth: widget.controller.text,
        latitude: widget.selectedCandidate?.latitude,
        longitude: widget.selectedCandidate?.longitude,
        timezone: widget.selectedCandidate?.ianaTimezone,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: t.labelMd(t.onSurface)),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          onChanged: (v) {
            if (widget.selectedCandidate != null &&
                v.trim() != widget.selectedCandidate!.displayLabel) {
              widget.onCandidateSelected(null);
            }
            _refreshSuggestions(v);
            widget.onTextChanged?.call();
          },
          onTap: () {
            if (widget.controller.text.trim().length >= 2) {
              _refreshSuggestions(widget.controller.text);
            }
          },
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: Icon(
              Icons.location_on_outlined,
              size: 18,
              color: t.primary,
            ),
            suffixIcon: widget.selectedCandidate != null
                ? const Icon(Icons.verified_rounded, size: 18, color: Color(0xFF1E7A4C))
                : (widget.controller.text.trim().isNotEmpty
                    ? IconButton(
                        tooltip: 'Search cities',
                        icon: const Icon(Icons.search_rounded, size: 18),
                        onPressed: () =>
                            _refreshSuggestions(widget.controller.text),
                      )
                    : null),
          ),
        ),
        if (_showSuggestions && _suggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.outlineVariant),
            ),
            child: Column(
              children: _suggestions.map((c) {
                final isSelected = widget.selectedCandidate == c;
                return InkWell(
                  onTap: () {
                    widget.controller.text = c.displayLabel;
                    widget.onCandidateSelected(c);
                    setState(() => _showSuggestions = false);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.public_rounded,
                          size: 15,
                          color: isSelected ? t.primary : t.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.displayLabel,
                                style: t.bodySm(t.onSurface).copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${c.latitude.toStringAsFixed(2)}°, ${c.longitude.toStringAsFixed(2)}° • ${c.ianaTimezone}',
                                style: t.monoMd(t.onSurfaceVariant).copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_rounded, size: 16, color: t.primary),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        if (widget.selectedCandidate != null) ...[
          const SizedBox(height: 6),
          Text(
            'Verified: ${widget.selectedCandidate!.latitude.toStringAsFixed(4)}°, ${widget.selectedCandidate!.longitude.toStringAsFixed(4)}° (${widget.selectedCandidate!.ianaTimezone})',
            style: t.monoMd(const Color(0xFF1E7A4C)).copyWith(fontSize: 11),
          ),
        ] else if (res.status == BirthplaceResolutionStatus.ambiguous &&
            res.candidates.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.rewardTokenContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: t.onRewardTokenContainer.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.message,
                  style: t.bodySm(t.onRewardTokenContainer).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: res.candidates.map((c) {
                    return ActionChip(
                      label: Text('${c.city}, ${c.region}, ${c.country}'),
                      onPressed: () {
                        widget.controller.text = c.displayLabel;
                        widget.onCandidateSelected(c);
                        setState(() => _showSuggestions = false);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
