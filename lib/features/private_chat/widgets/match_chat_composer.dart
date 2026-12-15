import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/media_service.dart';
import '../../../shared/widgets/editorial_tokens.dart';

/// Sticky Stitch bottom composer (`astromett_match_chat.html:165-179`) with
/// starter prompt chips, validated image attachment picking via [MediaService],
/// pill input, and blocked/unmatched guard bar.
class MatchChatComposer extends ConsumerStatefulWidget {
  const MatchChatComposer({
    super.key,
    required this.tokens,
    required this.isBlocked,
    required this.isMatchActive,
    required this.allowAttachments,
    required this.showStarterPrompts,
    required this.onUnblock,
    required this.onSend,
  });

  final EditorialTokens tokens;
  final bool isBlocked;
  final bool isMatchActive;
  final bool allowAttachments;
  final bool showStarterPrompts;
  final VoidCallback onUnblock;
  final Future<String?> Function({
    required String text,
    PickedMediaItem? attachment,
  }) onSend;

  @override
  ConsumerState<MatchChatComposer> createState() => _MatchChatComposerState();
}

class _MatchChatComposerState extends ConsumerState<MatchChatComposer> {
  final _textController = TextEditingController();
  PickedMediaItem? _pendingImage;
  bool _isPickingImage = false;
  bool _isSending = false;

  static const List<({String label, String text, bool primary})> _prompts = [
    (
      label: 'Ask about weekend coffee',
      text:
          'Our Venus-Moon insight looks calm today—free for coffee this weekend?',
      primary: true,
    ),
    (
      label: 'Astrology icebreaker',
      text: 'Do you follow Vedic astrology or just enjoy reading your Rashi?',
      primary: false,
    ),
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    if (_isPickingImage) return;
    MediaPickSource? source = MediaPickSource.fileExplorer;
    final isDesktopOrWeb =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;

    if (!isDesktopOrWeb) {
      source = await showModalBottomSheet<MediaPickSource>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.of(ctx).pop(MediaPickSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take Photo'),
                onTap: () => Navigator.of(ctx).pop(MediaPickSource.camera),
              ),
            ],
          ),
        ),
      );
      if (source == null) return;
    }

    setState(() => _isPickingImage = true);
    try {
      final picked = await ref
          .read(mediaServiceProvider)
          .pickImage(source: source);
      if (!mounted) return;
      if (picked != null) {
        setState(() => _pendingImage = picked);
      }
    } on MediaValidationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();
    if ((text.isEmpty && _pendingImage == null) || _isSending) return;
    setState(() => _isSending = true);
    final err = await widget.onSend(text: text, attachment: _pendingImage);
    if (!mounted) return;
    setState(() {
      _isSending = false;
      if (err == null) {
        _textController.clear();
        _pendingImage = null;
      }
    });
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tokens;

    if (widget.isBlocked || !widget.isMatchActive) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: t.surface,
          border: Border(top: BorderSide(color: t.outlineVariant)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, size: 17, color: t.onSurfaceVariant),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.isBlocked
                    ? 'You can\'t send messages in this conversation.'
                    : 'This match is no longer active.',
                style: t.bodyMd(t.onSurfaceVariant),
              ),
            ),
            if (widget.isBlocked) ...[
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: widget.onUnblock,
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.primary,
                  side: BorderSide(color: t.outlineVariant),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Unblock'),
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showStarterPrompts) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final p in _prompts)
                      Material(
                        color: p.primary
                            ? t.secondaryContainer
                            : t.softSurface,
                        shape: StadiumBorder(
                          side: p.primary
                              ? BorderSide.none
                              : BorderSide(color: t.outlineVariant),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            _textController.text = p.text;
                            _textController.selection =
                                TextSelection.collapsed(
                                  offset: p.text.length,
                                );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              p.label,
                              style: t.labelSm(
                                p.primary
                                    ? t.onSecondaryContainer
                                    : t.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              if (_pendingImage != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: t.softSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            _pendingImage!.bytes,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Text(
                            _pendingImage!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySm(t.onSurface),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => setState(() => _pendingImage = null),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: t.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              Row(
                children: [
                  if (widget.allowAttachments) ...[
                    Tooltip(
                      message: 'Attach photo',
                      child: Material(
                        color: t.softSurface,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _isPickingImage ? null : _pickAttachment,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 18,
                              color: t.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSend(),
                      style: t.bodyMd(t.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Write a thoughtful message...',
                        filled: true,
                        fillColor: t.softSurface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(color: t.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(color: t.outlineVariant),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Send message',
                    child: Material(
                      color: t.primary,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _isSending ? null : _handleSend,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: t.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
