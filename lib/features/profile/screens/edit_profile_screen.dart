import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../models/birth_details.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../astrology/engine/birthplace_resolver.dart';
import '../../astrology/providers/kundali_provider.dart';
import '../../astrology/widgets/birthplace_picker_field.dart';
import '../../authentication/providers/auth_provider.dart';
import '../providers/profile_photos_provider.dart';
import '../widgets/profile_inline_panels.dart';
import '../widgets/profile_photo_picker.dart';
import '../widgets/rashi_metadata.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _cityController;
  late TextEditingController _educationController;
  late TextEditingController _professionController;
  late TextEditingController _bioController;
  late TextEditingController _interestsController;
  late TextEditingController _birthTimeController;
  late TextEditingController _birthPlaceController;
  late String _marriageIntent;
  late DateTime _birthDate;
  late bool _unknownBirthTime;
  late String _selectedRashi;
  BirthplaceCandidate? _selectedBirthplace;
  bool _isPickingPhoto = false;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    final user =
        ref.read(authProvider).currentUser ?? DemoProfileFixture.demoUser;
    _nameController = TextEditingController(text: user.fullName);
    _cityController = TextEditingController(text: user.city);
    _educationController = TextEditingController(text: user.education);
    _professionController = TextEditingController(text: user.profession);
    _bioController = TextEditingController(text: user.bio);
    _interestsController = TextEditingController(
      text: user.interests.join(', '),
    );
    _marriageIntent = user.marriageIntent;
    _birthDate = user.birthDetails.dateOfBirth;
    _unknownBirthTime = user.birthDetails.hasUnknownBirthTime;
    _birthTimeController = TextEditingController(
      text: _unknownBirthTime ? '' : user.birthDetails.timeOfBirth,
    );
    _birthPlaceController = TextEditingController(
      text: user.birthDetails.placeOfBirth,
    );
    final rawRashi = user.birthDetails.rashi?.trim() ?? '';
    _selectedRashi = rawRashi.isNotEmpty
        ? RashiMetadata.sanskritFor(rawRashi)
        : RashiMetadata.sanskritFor(user.moonSign);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _educationController.dispose();
    _professionController.dispose();
    _bioController.dispose();
    _interestsController.dispose();
    _birthTimeController.dispose();
    _birthPlaceController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({String? replacePhotoId}) async {
    await pickAndConfirmProfilePhoto(
      context: context,
      ref: ref,
      replacePhotoId: replacePhotoId,
      onLoadingChanged: (v) {
        if (mounted) setState(() => _isPickingPhoto = v);
      },
      onError: (msg) {
        if (mounted) setState(() => _photoError = msg);
      },
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final user =
        ref.read(authProvider).currentUser ?? DemoProfileFixture.demoUser;
    final parsedInterests = _interestsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final nextTime = _unknownBirthTime
        ? 'Unknown'
        : _birthTimeController.text.trim();
    final nextPlace =
        _selectedBirthplace?.displayLabel ?? _birthPlaceController.text.trim();
    final birthChanged =
        _birthDate != user.birthDetails.dateOfBirth ||
        nextTime != user.birthDetails.timeOfBirth ||
        nextPlace != user.birthDetails.placeOfBirth ||
        _selectedBirthplace != null;

    final draftDetails = user.birthDetails.copyWith(
      dateOfBirth: _birthDate,
      timeOfBirth: nextTime,
      placeOfBirth: nextPlace,
      timeAccuracy: _unknownBirthTime
          ? BirthTimeAccuracy.unknown
          : (birthChanged
                ? BirthTimeAccuracy.exact
                : user.birthDetails.timeAccuracy),
      latitude: _selectedBirthplace?.latitude,
      longitude: _selectedBirthplace?.longitude,
      timezone: _selectedBirthplace?.ianaTimezone,
      rashi: _selectedRashi,
      clearCoordinates: birthChanged && _selectedBirthplace == null,
      clearDerived: birthChanged || _unknownBirthTime,
    );
    final enriched = KundaliNotifier.enrichBirthDetailsWithEngine(
      ownerName: _nameController.text.trim(),
      draft: draftDetails,
    );

    ref
        .read(authProvider.notifier)
        .updateCurrentUser(
          user.copyWith(
            fullName: _nameController.text.trim(),
            city: _cityController.text.trim(),
            education: _educationController.text.trim(),
            profession: _professionController.text.trim(),
            marriageIntent: _marriageIntent,
            zodiacSign: RashiMetadata.sunSignForDate(_birthDate),
            moonSign: RashiMetadata.englishFor(enriched.rashi ?? _selectedRashi),
            nakshatra: enriched.nakshatra ?? user.nakshatra,
            bio: _bioController.text.trim(),
            interests: parsedInterests,
            birthDetails: enriched,
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile and partner preferences updated.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final photos = ref.watch(profilePhotosProvider);

    return Scaffold(
      backgroundColor: t.background,
      body: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Profile',
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(RoutePaths.profile),
            title: 'Edit Profile & Preferences',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Form(
                    key: _formKey,
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profile Photos', style: t.headlineMd()),
                          const SizedBox(height: 4),
                          Text(
                            'Select JPG, JPEG, PNG, or WEBP images up to 10 MB. Stored locally for preview until backend upload is connected.',
                            style: t.bodySm(),
                          ),
                          if (_photoError != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: t.errorContainer,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: t.error),
                              ),
                              child: Text(
                                _photoError!,
                                style: t.bodySm(t.onErrorContainer),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final photo in photos)
                                _EditablePhotoTile(
                                  tokens: t,
                                  photo: photo,
                                  onPreview: () =>
                                      showFullPhotoPreviewDialog(context, photo),
                                  onSetPrimary: () => ref
                                      .read(profilePhotosProvider.notifier)
                                      .setPrimary(photo.id),
                                  onReplace: _isPickingPhoto
                                      ? null
                                      : () =>
                                          _pickPhoto(replacePhotoId: photo.id),
                                  onRemove: () => ref
                                      .read(profilePhotosProvider.notifier)
                                      .removePhoto(photo.id),
                                ),
                              ActionChip(
                                backgroundColor: t.softSurface,
                                side: BorderSide(color: t.outlineVariant),
                                avatar: _isPickingPhoto
                                    ? SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: t.primary,
                                        ),
                                      )
                                    : Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 16,
                                        color: t.primary,
                                      ),
                                label: Text(
                                  _isPickingPhoto ? 'Reading...' : 'Add Photo',
                                  style: t.labelMd(t.onSurface),
                                ),
                                onPressed: _isPickingPhoto
                                    ? null
                                    : () => _pickPhoto(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Full Name',
                            child: TextFormField(
                              controller: _nameController,
                              validator: (v) =>
                                  Validators.requiredField(v, label: 'Full name'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'City',
                            child: TextFormField(
                              controller: _cityController,
                              validator: (v) =>
                                  Validators.requiredField(v, label: 'City'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Education',
                            child: TextFormField(
                              controller: _educationController,
                              validator: (v) =>
                                  Validators.requiredField(v, label: 'Education'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Occupation / Profession',
                            child: TextFormField(
                              controller: _professionController,
                              validator: (v) => Validators.requiredField(
                                v,
                                label: 'Profession',
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Partner & Marriage Preference',
                            child: DropdownButtonFormField<String>(
                              initialValue: _marriageIntent,
                              isExpanded: true,
                              items: AppConstants.marriageIntents
                                  .map(
                                    (i) => DropdownMenuItem(
                                      value: i,
                                      child: Text(
                                        i,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _marriageIntent = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Interests (comma separated)',
                            child: TextFormField(
                              controller: _interestsController,
                            ),
                          ),
                          const SizedBox(height: 14),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Bio',
                            child: TextFormField(
                              controller: _bioController,
                              maxLines: 3,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Divider(color: t.outlineVariant),
                          const SizedBox(height: 14),
                          Text('Birth Details & Rashi', style: t.titleMd()),
                          const SizedBox(height: 4),
                          Text(
                            'Exact birth time stays private and is never displayed on public profiles.',
                            style: t.bodySm(),
                          ),
                          const SizedBox(height: 12),
                          EditorialLabeledField(
                            tokens: t,
                            label: 'Date of Birth',
                            child: InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _birthDate,
                                  firstDate: DateTime(1965),
                                  lastDate: DateTime(2007),
                                );
                                if (picked != null) {
                                  setState(() => _birthDate = picked);
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(
                                  color: t.softSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: t.outlineVariant),
                                ),
                                child: Text(
                                  Formatters.shortDate(_birthDate),
                                  style: t.monoMd(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Time of Birth', style: t.labelMd()),
                              InkWell(
                                onTap: () => setState(() {
                                  _unknownBirthTime = !_unknownBirthTime;
                                  if (_unknownBirthTime) {
                                    _birthTimeController.clear();
                                  }
                                }),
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
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Text('I don\'t know', style: t.bodySm()),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          TextFormField(
                            controller: _birthTimeController,
                            enabled: !_unknownBirthTime,
                            validator: (v) => Validators.birthTime(
                              v,
                              isUnknown: _unknownBirthTime,
                            ),
                            decoration: InputDecoration(
                              hintText: _unknownBirthTime
                                  ? 'Approximate (time unknown)'
                                  : 'e.g. 06:45 AM',
                            ),
                          ),
                          const SizedBox(height: 12),
                          BirthplacePickerField(
                            controller: _birthPlaceController,
                            selectedCandidate: _selectedBirthplace,
                            onCandidateSelected: (c) =>
                                setState(() => _selectedBirthplace = c),
                            label: 'Place of Birth',
                          ),
                          const SizedBox(height: 12),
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
                                      child: Text(
                                        '${r.sanskrit} (${r.english})',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedRashi = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _save,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                backgroundColor: t.primary,
                                foregroundColor: t.onPrimary,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Save Changes'),
                            ),
                          ),
                        ],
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
}

class _EditablePhotoTile extends StatelessWidget {
  const _EditablePhotoTile({
    required this.tokens,
    required this.photo,
    required this.onPreview,
    required this.onSetPrimary,
    required this.onReplace,
    required this.onRemove,
  });

  final EditorialTokens tokens;
  final ProfilePhotoItem photo;
  final VoidCallback onPreview;
  final VoidCallback onSetPrimary;
  final VoidCallback? onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: photo.isPrimary ? tokens.primary : tokens.outlineVariant,
          width: photo.isPrimary ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              InkWell(
                onTap: onPreview,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: Image.memory(
                    photo.bytes,
                    width: 132,
                    height: 92,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (photo.isPrimary)
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Primary',
                      style: tokens.labelSm(tokens.onPrimary),
                    ),
                  ),
                ),
              Positioned(
                right: 4,
                top: 4,
                child: Tooltip(
                  message: 'Remove photo',
                  child: InkWell(
                    onTap: onRemove,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.58),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: !photo.isPrimary
                      ? TextButton(
                          onPressed: onSetPrimary,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Set primary',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            'Active',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.labelSm(tokens.primary),
                          ),
                        ),
                ),
                IconButton(
                  tooltip: 'Replace photo',
                  onPressed: onReplace,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: Icon(
                    Icons.swap_horiz_rounded,
                    size: 16,
                    color: tokens.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
