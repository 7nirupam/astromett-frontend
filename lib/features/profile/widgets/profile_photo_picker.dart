import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../services/media_service.dart';
import '../providers/profile_photos_provider.dart';

String _formatFileSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}

Future<MediaPickSource?> _showMobileSourceSheet(
  BuildContext context,
  TargetPlatform platform,
) {
  final c = context.astroColors;
  final isIos = platform == TargetPlatform.iOS;

  return showModalBottomSheet<MediaPickSource>(
    context: context,
    backgroundColor: c.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusMd),
      ),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: c.borderSubtle,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
            Text(
              'Select Profile Photo',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'JPG, JPEG, PNG, or WEBP up to 10 MB',
              style: Theme.of(
                ctx,
              ).textTheme.labelSmall?.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              leading: Icon(
                Icons.photo_library_outlined,
                color: c.brandPrimary,
              ),
              title: Text(isIos ? 'Choose from Photos' : 'Choose from Gallery'),
              onTap: () => Navigator.of(ctx).pop(MediaPickSource.gallery),
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              leading: Icon(Icons.photo_camera_outlined, color: c.brandPrimary),
              title: const Text('Take a Photo using Camera'),
              onTap: () => Navigator.of(ctx).pop(MediaPickSource.camera),
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: c.textPrimary,
                side: BorderSide(color: c.borderSubtle),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool> pickAndConfirmProfilePhoto({
  required BuildContext context,
  required WidgetRef ref,
  ValueSetter<bool>? onLoadingChanged,
  ValueSetter<String?>? onError,
  bool makePrimaryDefault = false,
  String? replacePhotoId,
}) async {
  final platform = Theme.of(context).platform;
  final isMobileNative =
      !kIsWeb &&
      (platform == TargetPlatform.android || platform == TargetPlatform.iOS);

  MediaPickSource source = MediaPickSource.fileExplorer;
  if (isMobileNative) {
    final chosen = await _showMobileSourceSheet(context, platform);
    if (chosen == null) return false;
    source = chosen;
  }

  onError?.call(null);
  onLoadingChanged?.call(true);
  PickedMediaItem? picked;
  try {
    picked = await ref.read(mediaServiceProvider).pickImage(source: source);
  } on MediaValidationException catch (e) {
    onError?.call(e.message);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
    return false;
  } finally {
    onLoadingChanged?.call(false);
  }

  if (picked == null || !context.mounted) {
    return false;
  }

  final currentCount = ref.read(profilePhotosProvider).length;
  var makePrimary =
      replacePhotoId == null && (makePrimaryDefault || currentCount == 0);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final c = ctx.astroColors;
        return AlertDialog(
          backgroundColor: c.card.withValues(alpha: 0.98),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: BorderSide(color: c.borderSubtle),
          ),
          title: Text(
            replacePhotoId != null
                ? 'Confirm replacement photo'
                : 'Preview selected photo',
            style: Theme.of(ctx).textTheme.titleMedium,
          ),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: c.scaffoldBg,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: c.borderSubtle),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.memory(
                      picked!.bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Center(
                        child: Text(
                          'Unable to render image preview.',
                          style: TextStyle(color: c.error),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    picked.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${picked.mimeType.toUpperCase().replaceFirst('IMAGE/', '')} · ${_formatFileSize(picked.sizeBytes)}',
                    style: AppTypography.monoSm(c, color: c.textSecondary),
                  ),
                  if (replacePhotoId == null && currentCount > 0) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Material(
                      color: Colors.transparent,
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: makePrimary,
                        onChanged: (v) =>
                            setDialogState(() => makePrimary = v ?? false),
                        title: Text(
                          'Set as primary profile photo',
                          style: Theme.of(ctx).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Saved for local preview. Permanent storage activates when backend upload is connected.',
                    style: Theme.of(
                      ctx,
                    ).textTheme.labelSmall?.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: OutlinedButton.styleFrom(
                foregroundColor: c.brandPrimary,
                side: BorderSide(color: c.brandPrimary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.brandPrimary,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: Text(
                replacePhotoId != null ? 'Replace Photo' : 'Confirm Photo',
              ),
            ),
          ],
        );
      },
    ),
  );

  if (confirmed != true) return false;

  final notifier = ref.read(profilePhotosProvider.notifier);
  if (replacePhotoId != null) {
    notifier.replacePhoto(replacePhotoId, picked);
  } else {
    notifier.addPhoto(picked, makePrimary: makePrimary);
  }
  return true;
}

Future<void> showFullPhotoPreviewDialog(
  BuildContext context,
  ProfilePhotoItem photo,
) {
  final c = context.astroColors;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.card.withValues(alpha: 0.98),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(color: c.borderSubtle),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              photo.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(ctx).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        height: 320,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Image.memory(photo.bytes, fit: BoxFit.contain),
        ),
      ),
    ),
  );
}
