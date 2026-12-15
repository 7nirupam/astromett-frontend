import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/app_enums.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/chat_models.dart';

/// Sent / received bubble matching `astromett_match_chat.html`:
/// - Incoming: `#FFFFFF` surface, `1px #E2DAE9` border, bottom-left `8px` corner
/// - Outgoing: `#33095D` primary (or `primaryContainer` in dark mode), bottom-right `8px` corner
/// - External timestamp & delivery/read indicator below bubble
class MatchChatBubble extends StatelessWidget {
  const MatchChatBubble({
    super.key,
    required this.tokens,
    required this.message,
    required this.isMe,
    required this.showReadReceipts,
    this.onRetry,
    this.onReportMessage,
  });

  final EditorialTokens tokens;
  final PrivateMessage message;
  final bool isMe;
  final bool showReadReceipts;
  final VoidCallback? onRetry;
  final VoidCallback? onReportMessage;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final m = message;
    final isFailed = m.deliveryStatus == MessageDeliveryStatus.failed;
    final outBg = t.isDark ? t.primaryContainer : t.primary;
    final outFg = t.isDark ? t.onPrimaryContainer : t.onPrimary;

    final statusSuffix = switch (m.deliveryStatus) {
      MessageDeliveryStatus.sending => ' · Sending',
      MessageDeliveryStatus.sent => ' · Sent',
      MessageDeliveryStatus.delivered => ' · Delivered',
      MessageDeliveryStatus.read => showReadReceipts ? ' · Read' : ' · Delivered',
      MessageDeliveryStatus.failed => ' · Failed',
    };

    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMe ? outBg : t.surface,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(24),
          topRight: const Radius.circular(24),
          bottomLeft: Radius.circular(isMe ? 24 : 8),
          bottomRight: Radius.circular(isMe ? 8 : 24),
        ),
        border: isMe ? null : Border.all(color: t.outlineVariant),
        boxShadow: (!isMe && !t.isDark)
            ? [
                BoxShadow(
                  color: t.ambientShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (m.localAttachmentBytes != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                m.localAttachmentBytes!,
                width: 220,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
          ] else if (m.attachmentName != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isMe
                    ? outFg.withValues(alpha: 0.14)
                    : t.softSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 16,
                    color: isMe ? outFg : t.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      m.attachmentName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySm(isMe ? outFg : t.onSurface),
                    ),
                  ),
                ],
              ),
            ),
            if (m.text.isNotEmpty) const SizedBox(height: 6),
          ],
          if (m.text.isNotEmpty)
            Text(
              m.text,
              style: t.bodyMd(isMe ? outFg : t.onSurface),
            ),
        ],
      ),
    );

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onLongPress: () => _showMessageActions(context),
              child: bubble,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: EdgeInsets.only(
                left: isMe ? 0 : 4,
                right: isMe ? 4 : 0,
              ),
              child: Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${Formatters.time12h(m.sentAt)}${isMe ? statusSuffix : ''}',
                    style: t.labelSm(
                      isFailed ? t.error : t.onSurfaceVariant,
                      true,
                    ),
                  ),
                  if (isFailed && onRetry != null)
                    InkWell(
                      onTap: onRetry,
                      child: Text(
                        'Tap to retry',
                        style: t
                            .labelSm(t.primary)
                            .copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  if (m.reportedBySelf)
                    Text('Reported', style: t.labelSm(t.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMessageActions(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.text.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('Copy message'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: message.text));
                  Navigator.of(ctx).pop();
                },
              ),
            if (!isMe && onReportMessage != null && !message.reportedBySelf)
              ListTile(
                leading: Icon(Icons.flag_outlined, color: tokens.error),
                title: const Text('Report message'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onReportMessage!();
                },
              ),
          ],
        ),
      ),
    );
  }
}
