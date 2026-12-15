import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../models/birth_details.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../astrology/engine/birthplace_resolver.dart';
import '../../astrology/providers/kundali_provider.dart';
import '../../astrology/widgets/birthplace_picker_field.dart';
import '../../profile/widgets/profile_inline_panels.dart';
import '../../profile/widgets/rashi_metadata.dart';
import '../providers/auth_provider.dart';

/// 3-step contextual onboarding & birth blueprint wizard matching
/// `astromett_birth_rashi_setup.html` across Mobile, Tablet, and Desktop in
/// Light & Dark themes while saving strictly into `authProvider`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _step1FormKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _birthTimeController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _cityController;
  late final TextEditingController _professionController;
  late final TextEditingController _bioController;

  int _step = 1;
  DateTime _birthDate = DateTime(1998, 10, 14);
  bool _unknownBirthTime = false;
  String _gender = 'Prefer not to say';
  String _selectedRashi = 'Tula';
  String _nakshatra = 'Rohini';
  String _marriageIntent = AppConstants.marriageIntents.first;
  BirthplaceCandidate? _selectedBirthplace;
  final Set<String> _selectedVibes = {};

  static const List<String> _vibeTags = [
    'Calm listener',
    'Coffee & books',
    'Mindfulness',
    'Classical music',
    'Travel',
    'Vedic wisdom',
    'Art galleries',
  ];

  @override
  void initState() {
    super.initState();
    final current = ref.read(authProvider).currentUser;
    _nameController = TextEditingController(text: current?.fullName ?? '');
    _birthDate = current?.birthDetails.dateOfBirth ?? DateTime(1998, 10, 14);
    final existingTime = current?.birthDetails.timeOfBirth ?? '';
    _birthTimeController = TextEditingController(text: existingTime);
    _unknownBirthTime = existingTime.toLowerCase() == 'unknown';
    _birthPlaceController = TextEditingController(
      text: current?.birthDetails.placeOfBirth ?? '',
    );
    _cityController = TextEditingController(text: current?.city ?? '');
    _professionController = TextEditingController(
      text: current?.profession ?? '',
    );
    _bioController = TextEditingController(text: current?.bio ?? '');

    if (current != null) {
      if (current.gender.trim().isNotEmpty) {
        _gender = current.gender;
      }
      final rawRashi = current.birthDetails.rashi?.trim() ?? '';
      _selectedRashi = rawRashi.isNotEmpty
          ? RashiMetadata.sanskritFor(rawRashi)
          : RashiMetadata.sanskritFor(current.zodiacSign);
      if (AppConstants.nakshatras.contains(current.nakshatra)) {
        _nakshatra = current.nakshatra;
      }
      if (AppConstants.marriageIntents.contains(current.marriageIntent)) {
        _marriageIntent = current.marriageIntent;
      }
      _selectedVibes.addAll(current.interests);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthTimeController.dispose();
    _birthPlaceController.dispose();
    _cityController.dispose();
    _professionController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1965),
      lastDate: DateTime(2007),
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  void _complete() {
    final current = ref.read(authProvider).currentUser;
    if (current == null) return;

    final timeValue = _unknownBirthTime
        ? 'Unknown'
        : _birthTimeController.text.trim();
      final enriched = KundaliNotifier.enrichBirthDetailsWithEngine(
        ownerName: _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : current.fullName,
        draft: BirthDetails(
          dateOfBirth: _birthDate,
          timeOfBirth: timeValue,
          placeOfBirth:
              _selectedBirthplace?.displayLabel ?? _birthPlaceController.text.trim(),
          timeAccuracy: _unknownBirthTime
              ? BirthTimeAccuracy.unknown
              : BirthTimeAccuracy.exact,
          latitude: _selectedBirthplace?.latitude,
          longitude: _selectedBirthplace?.longitude,
          timezone: _selectedBirthplace?.ianaTimezone,
          nakshatra: _nakshatra,
          rashi: _selectedRashi,
        ),
      );
      final updated = current.copyWith(
        fullName: _nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()
            : current.fullName,
        gender: _gender,
        city: _cityController.text.trim().isNotEmpty
            ? _cityController.text.trim()
            : current.city,
        profession: _professionController.text.trim().isNotEmpty
            ? _professionController.text.trim()
            : current.profession,
        zodiacSign: RashiMetadata.sunSignForDate(_birthDate),
        moonSign: RashiMetadata.englishFor(enriched.rashi ?? _selectedRashi),
        nakshatra: enriched.nakshatra ?? _nakshatra,
        marriageIntent: _marriageIntent,
        interests: _selectedVibes.toList(),
        bio: _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : current.bio,
        birthDetails: enriched,
      );
      ref.read(authProvider.notifier).completeOnboarding(updated);
  }

  void _next() {
    if (_step == 1) {
      if (!(_step1FormKey.currentState?.validate() ?? true)) return;
      setState(() => _step = 2);
      return;
    }
    if (_step == 2) {
      setState(() => _step = 3);
      return;
    }
    _complete();
  }

  void _back() {
    if (_step > 1) {
      setState(() => _step--);
    } else if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final isMobile = Responsive.isMobile(context);

    const stepLabels = [
      'Step 1 of 3 · Birth Details',
      'Step 2 of 3 · Rashi Selection',
      'Step 3 of 3 · Intentions',
    ];
    const ctaLabels = [
      'Continue to Rashi',
      'Continue to Intentions',
      'Enter Astromett Home',
    ];

    return Scaffold(
      backgroundColor: t.background,
      body: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: _step > 1 ? 'Previous step' : 'Back',
            onBack: _back,
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stepLabels[_step - 1],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelMd(t.secondary),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 128,
                  height: 6,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _step / 3,
                      backgroundColor: t.surfaceContainer,
                      valueColor: AlwaysStoppedAnimation<Color>(t.primary),
                    ),
                  ),
                ),
              ],
            ),
            trailing: TextButton(
              onPressed: _complete,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Skip', style: t.labelMd(t.onSurfaceVariant)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                24,
                isMobile ? 16 : 24,
                28,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _step == 1
                      ? _buildStep1(t)
                      : (_step == 2 ? _buildStep2(t) : _buildStep3(t)),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: t.surface,
              border: Border(top: BorderSide(color: t.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: t.primary,
                          foregroundColor: t.onPrimary,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(ctaLabels[_step - 1]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1(EditorialTokens t) {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your birth blueprint', style: t.headlineLg()),
          const SizedBox(height: 4),
          Text(
            'Used only to calculate your Rashi and compatibility insights. Exact birth time stays private.',
            style: t.bodyMd(),
          ),
          const SizedBox(height: 20),
          EditorialSurfaceCard(
            tokens: t,
            radius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditorialLabeledField(
                  tokens: t,
                  label: 'Full name',
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Your full name',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                EditorialLabeledField(
                  tokens: t,
                  label: 'Date of birth',
                  child: InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cake_outlined,
                            size: 18,
                            color: t.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            Formatters.shortDate(_birthDate),
                            style: t.bodyLg(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Time of birth',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelMd(t.onSurface),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => setState(() {
                        _unknownBirthTime = !_unknownBirthTime;
                        if (_unknownBirthTime) {
                          _birthTimeController.clear();
                        }
                      }),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _unknownBirthTime,
                            onChanged: (v) => setState(() {
                              _unknownBirthTime = v ?? false;
                              if (_unknownBirthTime) {
                                _birthTimeController.clear();
                              }
                            }),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 2),
                          Text('I don\'t know', style: t.bodySm()),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _birthTimeController,
                  enabled: !_unknownBirthTime,
                  validator: (v) {
                    if (_unknownBirthTime ||
                        (v == null || v.trim().isEmpty)) {
                      return null;
                    }
                    return Validators.birthTime(v, isUnknown: false);
                  },
                  decoration: InputDecoration(
                    hintText: _unknownBirthTime
                        ? 'Approximate chart will be used'
                        : 'e.g. 06:45 AM',
                  ),
                ),
                const SizedBox(height: 14),
                BirthplacePickerField(
                  controller: _birthPlaceController,
                  selectedCandidate: _selectedBirthplace,
                  onCandidateSelected: (c) =>
                      setState(() => _selectedBirthplace = c),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: EditorialLabeledField(
                        tokens: t,
                        label: 'I am',
                        child: DropdownButtonFormField<String>(
                          initialValue: _gender,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'Woman', child: Text('Woman')),
                            DropdownMenuItem(value: 'Man', child: Text('Man')),
                            DropdownMenuItem(
                              value: 'Non-binary',
                              child: Text('Non-binary'),
                            ),
                            DropdownMenuItem(
                              value: 'Prefer not to say',
                              child: Text('Prefer not to say'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _gender = v);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: EditorialLabeledField(
                        tokens: t,
                        label: 'Current city',
                        child: TextFormField(
                          controller: _cityController,
                          decoration: const InputDecoration(hintText: 'City'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2(EditorialTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Select your Rashi', style: t.headlineLg()),
        const SizedBox(height: 4),
        Text(
          'Select your Vedic Moon Rashi if known; Sun sign (${RashiMetadata.sunSignForDate(_birthDate)}) is derived from your birth date.',
          style: t.bodyMd(),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: RashiMetadata.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.94,
          ),
          itemBuilder: (context, index) {
            final item = RashiMetadata.all[index];
            final active = item.sanskrit == _selectedRashi;
            return Material(
              color: active ? t.primaryContainer : t.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: active ? t.primary : t.outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => _selectedRashi = item.sanskrit),
                hoverColor: t.softSurface,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: active ? t.primary : t.onSurface,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.sanskrit,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelMd(active ? t.primary : t.onSurface),
                      ),
                      Text(
                        item.english,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySm(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        EditorialSurfaceCard(
          tokens: t,
          radius: 20,
          padding: const EdgeInsets.all(16),
          child: EditorialLabeledField(
            tokens: t,
            label: 'Nakshatra',
            child: DropdownButtonFormField<String>(
              initialValue: _nakshatra,
              isExpanded: true,
              items: AppConstants.nakshatras
                  .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _nakshatra = v);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3(EditorialTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your intentions & vibe', style: t.headlineLg()),
        const SizedBox(height: 4),
        Text(
          'Helps Astromett surface people who share your pace and values.',
          style: t.bodyMd(),
        ),
        const SizedBox(height: 20),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Relationship goal', style: t.titleMd()),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final intent in AppConstants.marriageIntents)
                    ChoiceChip(
                      label: Text(intent),
                      selected: _marriageIntent == intent,
                      selectedColor: t.primary,
                      backgroundColor: t.softSurface,
                      labelStyle: t.labelMd(
                        _marriageIntent == intent ? t.onPrimary : t.onSurface,
                      ),
                      side: BorderSide(
                        color: _marriageIntent == intent
                            ? t.primary
                            : t.outlineVariant,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) =>
                          setState(() => _marriageIntent = intent),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        EditorialSurfaceCard(
          tokens: t,
          radius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Personality & interests', style: t.titleMd()),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in _vibeTags)
                    FilterChip(
                      label: Text(tag),
                      selected: _selectedVibes.contains(tag),
                      selectedColor: t.secondaryContainer,
                      backgroundColor: t.softSurface,
                      labelStyle: t.labelMd(
                        _selectedVibes.contains(tag)
                            ? t.onSecondaryContainer
                            : t.onSurface,
                      ),
                      side: BorderSide(
                        color: _selectedVibes.contains(tag)
                            ? t.secondary
                            : t.outlineVariant,
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _selectedVibes.add(tag);
                        } else {
                          _selectedVibes.remove(tag);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              EditorialLabeledField(
                tokens: t,
                label: 'Short bio (optional)',
                child: TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Share what matters most to you...',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
