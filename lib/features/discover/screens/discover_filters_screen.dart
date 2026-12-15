import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/discover_filter.dart';
import '../providers/discover_provider.dart';

/// Full-page Discovery Preferences screen harmonized with `EditorialTokens`
/// and `EditorialContextualHeader`.
class DiscoverFiltersScreen extends ConsumerStatefulWidget {
  const DiscoverFiltersScreen({super.key});

  @override
  ConsumerState<DiscoverFiltersScreen> createState() =>
      _DiscoverFiltersScreenState();
}

class _DiscoverFiltersScreenState extends ConsumerState<DiscoverFiltersScreen> {
  late RangeValues _ageRange;
  late TextEditingController _cityController;
  late TextEditingController _educationController;
  String? _zodiacSign;
  String? _marriageIntent;
  bool _verifiedOnly = false;
  double _minCompatibility = 0;

  @override
  void initState() {
    super.initState();
    final f = ref.read(discoverFilterProvider);
    _ageRange = RangeValues(f.minAge.toDouble(), f.maxAge.toDouble());
    _cityController = TextEditingController(text: f.city);
    _educationController = TextEditingController(text: f.education);
    _zodiacSign = f.zodiacSign;
    _marriageIntent = f.marriageIntent;
    _verifiedOnly = f.verifiedOnly;
    _minCompatibility = f.minCompatibility.toDouble();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  void _apply() {
    ref.read(discoverFilterProvider.notifier).applyFilter(
          DiscoverFilter(
            minAge: _ageRange.start.round(),
            maxAge: _ageRange.end.round(),
            city: _cityController.text.trim(),
            education: _educationController.text.trim(),
            zodiacSign: _zodiacSign,
            marriageIntent: _marriageIntent,
            verifiedOnly: _verifiedOnly,
            minCompatibility: _minCompatibility.round(),
          ),
        );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.discover);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.discover);
      }
    }

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Matches',
            onBack: goBack,
            title: 'Discovery Preferences',
            trailing: TextButton(
              onPressed: () {
                ref.read(discoverFilterProvider.notifier).reset();
                goBack();
              },
              child: Text('Reset', style: t.labelMd(t.secondary)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EditorialSurfaceCard(
                        tokens: t,
                        radius: 24,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Age range',
                                  style: t.titleMd(t.onSurface),
                                ),
                                Text(
                                  '${_ageRange.start.round()} – ${_ageRange.end.round()} yrs',
                                  style: t.monoMd(t.primary),
                                ),
                              ],
                            ),
                            RangeSlider(
                              values: _ageRange,
                              min: 21,
                              max: 45,
                              divisions: 24,
                              activeColor: t.primary,
                              onChanged: (v) => setState(() => _ageRange = v),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _cityController,
                              decoration: InputDecoration(
                                labelText: 'Preferred City',
                                hintText: 'e.g. Bengaluru, Mumbai, Pune',
                                filled: true,
                                fillColor: t.softSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _educationController,
                              decoration: InputDecoration(
                                labelText: 'Education',
                                hintText: 'e.g. MBA, M.Arch, M.D.',
                                filled: true,
                                fillColor: t.softSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String?>(
                              initialValue: _zodiacSign,
                              dropdownColor: t.surface,
                              decoration: InputDecoration(
                                labelText: 'Zodiac Sign',
                                filled: true,
                                fillColor: t.softSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Any Sign'),
                                ),
                                ...AppConstants.zodiacSigns.map(
                                  (z) => DropdownMenuItem(
                                    value: z,
                                    child: Text(z),
                                  ),
                                ),
                              ],
                              onChanged: (v) => setState(() => _zodiacSign = v),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String?>(
                              initialValue: _marriageIntent,
                              dropdownColor: t.surface,
                              decoration: InputDecoration(
                                labelText: 'Relationship Intent',
                                filled: true,
                                fillColor: t.softSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: t.outlineVariant,
                                  ),
                                ),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Any Intent'),
                                ),
                                ...AppConstants.marriageIntents.map(
                                  (i) => DropdownMenuItem(
                                    value: i,
                                    child: Text(i),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _marriageIntent = v),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Minimum Compatibility',
                                  style: t.titleMd(t.onSurface),
                                ),
                                Text(
                                  '${_minCompatibility.round()}%',
                                  style: t.monoMd(t.primary),
                                ),
                              ],
                            ),
                            Slider(
                              value: _minCompatibility,
                              min: 0,
                              max: 95,
                              divisions: 19,
                              activeColor: t.primary,
                              onChanged: (v) =>
                                  setState(() => _minCompatibility = v),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _verifiedOnly,
                              activeThumbColor: t.primary,
                              title: Text(
                                'Verified profiles only',
                                style: t.bodyMd(t.onSurface),
                              ),
                              onChanged: (v) =>
                                  setState(() => _verifiedOnly = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _apply,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: t.primary,
                          foregroundColor: t.onPrimary,
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: Text(
                          'Apply Filters',
                          style: t.labelLg(t.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
