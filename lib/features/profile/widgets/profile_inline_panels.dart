import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../models/birth_details.dart';
import '../../../models/user_profile.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../astrology/engine/birthplace_resolver.dart';
import '../../astrology/providers/kundali_provider.dart';
import '../../astrology/widgets/birthplace_picker_field.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../discover/providers/discover_provider.dart';
import '../../follow/providers/follow_provider.dart';
import '../providers/profile_photos_provider.dart';
import 'profile_photo_picker.dart';
import 'rashi_metadata.dart';

class EditorialLabeledField extends StatelessWidget {
  const EditorialLabeledField({
    super.key,
    required this.tokens,
    required this.label,
    required this.child,
  });

  final EditorialTokens tokens;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tokens.labelMd(tokens.onSurface)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class ProfileInlineEditPanel extends ConsumerStatefulWidget {
  const ProfileInlineEditPanel({
    super.key,
    required this.tokens,
    required this.user,
  });

  final EditorialTokens tokens;
  final UserProfile user;

  @override
  ConsumerState<ProfileInlineEditPanel> createState() =>
      _ProfileInlineEditPanelState();
}

class _ProfileInlineEditPanelState
    extends ConsumerState<ProfileInlineEditPanel> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _occupationController;
  late TextEditingController _educationController;
  late TextEditingController _cityController;
  late TextEditingController _aboutController;
  late List<String> _interests;
  bool _isPickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _occupationController = TextEditingController(text: widget.user.profession);
    _educationController = TextEditingController(text: widget.user.education);
    _cityController = TextEditingController(text: widget.user.city);
    _aboutController = TextEditingController(text: widget.user.bio);
    _interests = List<String>.from(widget.user.interests);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _occupationController.dispose();
    _educationController.dispose();
    _cityController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _addInterest() async {
    final ctrl = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add interest'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Classical music'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (added != null && added.isNotEmpty && !_interests.contains(added)) {
      setState(() => _interests.add(added));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final photos = ref.watch(profilePhotosProvider);
    final primaryPhoto = photos.isEmpty
        ? null
        : photos.firstWhere((p) => p.isPrimary, orElse: () => photos.first);

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit personal profile', style: t.headlineMd()),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: t.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.outlineVariant),
                  ),
                  child: primaryPhoto != null
                      ? Image.memory(
                          primaryPhoto.bytes,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        )
                      : Text(
                          widget.user.initials,
                          style: t.titleMd(t.primary),
                        ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _isPickingPhoto
                      ? null
                      : () => pickAndConfirmProfilePhoto(
                          context: context,
                          ref: ref,
                          makePrimaryDefault: true,
                          replacePhotoId: primaryPhoto?.id,
                          onLoadingChanged: (v) {
                            if (mounted) setState(() => _isPickingPhoto = v);
                          },
                        ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    foregroundColor: t.primary,
                    side: BorderSide(color: t.outlineVariant),
                    backgroundColor: t.softSurface,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(_isPickingPhoto ? 'Reading...' : 'Change photo'),
                ),
                if (primaryPhoto != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => ref
                        .read(profilePhotosProvider.notifier)
                        .removePhoto(primaryPhoto.id),
                    child: Text('Remove', style: TextStyle(color: t.error)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: EditorialLabeledField(
                    tokens: t,
                    label: 'Full name',
                    child: TextFormField(
                      controller: _nameController,
                      validator: (v) =>
                          Validators.requiredField(v, label: 'Full name'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: EditorialLabeledField(
                    tokens: t,
                    label: 'Occupation',
                    child: TextFormField(controller: _occupationController),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: EditorialLabeledField(
                    tokens: t,
                    label: 'Education',
                    child: TextFormField(controller: _educationController),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: EditorialLabeledField(
                    tokens: t,
                    label: 'City',
                    child: TextFormField(controller: _cityController),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Visible to all verified members on Discover',
              style: t.bodySm(),
            ),
            const SizedBox(height: 16),
            EditorialLabeledField(
              tokens: t,
              label: 'About',
              child: TextFormField(controller: _aboutController, maxLines: 3),
            ),
            const SizedBox(height: 16),
            Text('Interests', style: t.labelMd()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in _interests)
                  InkWell(
                    onTap: () => setState(() => _interests.remove(tag)),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: t.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: t.secondary.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: t.labelMd(t.onSecondaryContainer),
                      ),
                    ),
                  ),
                InkWell(
                  onTap: _addInterest,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Text('+ Add interest', style: t.labelMd(t.onSurface)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Shared interests highlight compatibility on match cards',
              style: t.bodySm(),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  ref
                      .read(authProvider.notifier)
                      .updateCurrentUser(
                        widget.user.copyWith(
                          fullName: _nameController.text.trim(),
                          profession: _occupationController.text.trim(),
                          education: _educationController.text.trim(),
                          city: _cityController.text.trim(),
                          bio: _aboutController.text.trim(),
                          interests: _interests,
                        ),
                      );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated.')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  backgroundColor: t.primary,
                  foregroundColor: t.onPrimary,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Save changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInlineBirthDetailsPanel extends ConsumerStatefulWidget {
  const ProfileInlineBirthDetailsPanel({
    super.key,
    required this.tokens,
    required this.user,
  });

  final EditorialTokens tokens;
  final UserProfile user;

  @override
  ConsumerState<ProfileInlineBirthDetailsPanel> createState() =>
      _ProfileInlineBirthDetailsPanelState();
}

class _ProfileInlineBirthDetailsPanelState
    extends ConsumerState<ProfileInlineBirthDetailsPanel> {
  late TextEditingController _timeController;
  late TextEditingController _placeController;
  late DateTime _birthDate;
  late BirthTimeAccuracy _accuracy;
  late String _selectedRashi;
  BirthplaceCandidate? _selectedPlace;

  @override
  void initState() {
    super.initState();
    _birthDate = widget.user.birthDetails.dateOfBirth;
    _accuracy = widget.user.birthDetails.timeAccuracy;
    _timeController = TextEditingController(
      text: widget.user.birthDetails.timeOfBirth,
    );
    _placeController = TextEditingController(
      text: widget.user.birthDetails.placeOfBirth,
    );
    final rawRashi = widget.user.birthDetails.rashi?.trim() ?? '';
    _selectedRashi = rawRashi.isNotEmpty
        ? RashiMetadata.sanskritFor(rawRashi)
        : RashiMetadata.sanskritFor(widget.user.moonSign);
  }

  @override
  void dispose() {
    _timeController.dispose();
    _placeController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    final user = widget.user;

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Birth Details', style: t.headlineMd()),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: user.birthDetails.isChartVerified
                  ? t.secondaryContainer
                  : t.softSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: t.outlineVariant),
            ),
            child: Text(
              user.birthDetails.isChartVerified
                  ? 'Verified Vedic chart'
                  : 'Chart unverified · ${user.birthDetails.timeAccuracy.label}',
              style: t.labelSm(t.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: t.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Private by default. Used only to calculate compatibility.',
                    style: t.bodyMd(t.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: EditorialLabeledField(
                  tokens: t,
                  label: 'Date of birth',
                  child: InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: t.softSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              Formatters.shortDate(_birthDate),
                              style: t.monoMd(),
                            ),
                          ),
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: t.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: EditorialLabeledField(
                  tokens: t,
                  label: 'Time of birth',
                  child: TextFormField(
                    controller: _timeController,
                    enabled: _accuracy != BirthTimeAccuracy.unknown,
                    style: t.monoMd(),
                    decoration: InputDecoration(
                      hintText: _accuracy == BirthTimeAccuracy.unknown
                          ? 'Unknown'
                          : '06:00 AM',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EditorialLabeledField(
                  tokens: t,
                  label: 'Time accuracy',
                  child: DropdownButtonFormField<BirthTimeAccuracy>(
                    initialValue: _accuracy,
                    isExpanded: true,
                    items: BirthTimeAccuracy.values
                        .map(
                          (acc) => DropdownMenuItem(
                            value: acc,
                            child: Text(
                              acc.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _accuracy = v;
                        if (v == BirthTimeAccuracy.unknown) {
                          _timeController.text = 'Unknown';
                        } else if (_timeController.text.trim().toLowerCase() ==
                            'unknown') {
                          _timeController.clear();
                        }
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BirthplacePickerField(
                  controller: _placeController,
                  selectedCandidate: _selectedPlace,
                  onCandidateSelected: (c) => setState(() => _selectedPlace = c),
                  label: 'Place of birth',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          EditorialLabeledField(
            tokens: t,
            label: 'Rashi (Moon Sign)',
            child: DropdownButtonFormField<String>(
              initialValue: _selectedRashi,
              isExpanded: true,
              items: RashiMetadata.all
                  .map(
                    (r) => DropdownMenuItem(
                      value: r.sanskrit,
                      child: Text('${r.sanskrit} (${r.english})'),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedRashi = v);
              },
            ),
          ),
          const SizedBox(height: 14),
          Text('Birth time visibility', style: t.labelMd()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Only me'),
                selected: !user.showBirthTimeToFollowers,
                onSelected: (_) => ref
                    .read(authProvider.notifier)
                    .updateCurrentUser(
                      user.copyWith(showBirthTimeToFollowers: false),
                    ),
              ),
              ChoiceChip(
                label: const Text('Mutual matches'),
                selected: user.showBirthTimeToFollowers,
                onSelected: (_) => ref
                    .read(authProvider.notifier)
                    .updateCurrentUser(
                      user.copyWith(showBirthTimeToFollowers: true),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                final nextPlace =
                    _selectedPlace?.displayLabel ?? _placeController.text.trim();
                final nextTime = _accuracy == BirthTimeAccuracy.unknown
                    ? 'Unknown'
                    : _timeController.text.trim();
                final birthChanged =
                    _birthDate != user.birthDetails.dateOfBirth ||
                    nextTime != user.birthDetails.timeOfBirth ||
                    nextPlace != user.birthDetails.placeOfBirth ||
                    _selectedPlace != null;

                final draft = user.birthDetails.copyWith(
                  dateOfBirth: _birthDate,
                  timeOfBirth: nextTime,
                  placeOfBirth: nextPlace,
                  timeAccuracy: _accuracy,
                  latitude: _selectedPlace?.latitude,
                  longitude: _selectedPlace?.longitude,
                  timezone: _selectedPlace?.ianaTimezone,
                  rashi: _selectedRashi,
                  clearCoordinates: birthChanged && _selectedPlace == null,
                  clearDerived:
                      birthChanged || _accuracy == BirthTimeAccuracy.unknown,
                );
                final enriched = KundaliNotifier.enrichBirthDetailsWithEngine(
                  ownerName: user.fullName,
                  draft: draft,
                );

                ref
                    .read(authProvider.notifier)
                    .updateCurrentUser(
                      user.copyWith(
                        zodiacSign: RashiMetadata.sunSignForDate(_birthDate),
                        moonSign:
                            RashiMetadata.englishFor(enriched.rashi ?? _selectedRashi),
                        nakshatra: enriched.nakshatra ?? user.nakshatra,
                        birthDetails: enriched,
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Birth details updated.')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                backgroundColor: t.primary,
                foregroundColor: t.onPrimary,
                shape: const StadiumBorder(),
              ),
              child: const Text('Save birth details'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileInlinePartnerPreferencesPanel extends ConsumerStatefulWidget {
  const ProfileInlinePartnerPreferencesPanel({
    super.key,
    required this.tokens,
    required this.user,
  });

  final EditorialTokens tokens;
  final UserProfile user;

  @override
  ConsumerState<ProfileInlinePartnerPreferencesPanel> createState() =>
      _ProfileInlinePartnerPreferencesPanelState();
}

class _ProfileInlinePartnerPreferencesPanelState
    extends ConsumerState<ProfileInlinePartnerPreferencesPanel> {
  late String _marriageIntent;
  late TextEditingController _locationCtrl;
  late TextEditingController _educationCtrl;

  @override
  void initState() {
    super.initState();
    _marriageIntent = widget.user.marriageIntent;
    _locationCtrl = TextEditingController(text: widget.user.city);
    _educationCtrl = TextEditingController(text: widget.user.education);
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _educationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;
    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Partner Preferences', style: t.headlineMd()),
          const SizedBox(height: 16),
          EditorialLabeledField(
            tokens: t,
            label: 'Marriage timeline',
            child: DropdownButtonFormField<String>(
              initialValue: _marriageIntent,
              isExpanded: true,
              items: AppConstants.marriageIntents
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(i, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _marriageIntent = v);
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: EditorialLabeledField(
                  tokens: t,
                  label: 'Preferred location',
                  child: TextFormField(controller: _locationCtrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: EditorialLabeledField(
                  tokens: t,
                  label: 'Education',
                  child: TextFormField(controller: _educationCtrl),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                ref
                    .read(authProvider.notifier)
                    .updateCurrentUser(
                      widget.user.copyWith(
                        marriageIntent: _marriageIntent,
                        city: _locationCtrl.text.trim(),
                        education: _educationCtrl.text.trim(),
                      ),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Partner preferences updated.')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                backgroundColor: t.primary,
                foregroundColor: t.onPrimary,
                shape: const StadiumBorder(),
              ),
              child: const Text('Update preferences'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileInlineFollowRequestsPanel extends ConsumerWidget {
  const ProfileInlineFollowRequestsPanel({
    super.key,
    required this.tokens,
    required this.incomingIds,
  });

  final EditorialTokens tokens;
  final Set<String> incomingIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tokens;
    final profiles = ref.watch(discoverProfilesSourceProvider);

    return EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Follow Requests', style: t.headlineMd()),
          const SizedBox(height: 4),
          Text(
            'When Private profile is enabled, members must request to follow you before seeing your full profile details.',
            style: t.bodyMd(),
          ),
          const SizedBox(height: 16),
          if (incomingIds.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'No pending follow requests.',
                      style: t.bodyMd(),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(RoutePaths.followRequests),
                    child: Text('View all', style: t.labelLg(t.primary)),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                for (final id in incomingIds)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Builder(
                      builder: (context) {
                        final match = profiles.where((p) => p.id == id);
                        final name = match.isNotEmpty
                            ? match.first.fullName
                            : id;
                        final sign = match.isNotEmpty
                            ? match.first.zodiacSign
                            : 'Member';
                        final initials = match.isNotEmpty
                            ? match.first.initials
                            : id.substring(0, 2).toUpperCase();
                        return Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: t.surfaceContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(initials, style: t.labelMd(t.primary)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: t.titleMd()),
                                  Text(sign, style: t.bodySm(t.secondary)),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => ref
                                  .read(followProvider.notifier)
                                  .acceptIncomingRequest(id),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                backgroundColor: t.primary,
                                foregroundColor: t.onPrimary,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Accept'),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton(
                              onPressed: () => ref
                                  .read(followProvider.notifier)
                                  .declineIncomingRequest(id),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                              ),
                              child: const Text('Decline'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
