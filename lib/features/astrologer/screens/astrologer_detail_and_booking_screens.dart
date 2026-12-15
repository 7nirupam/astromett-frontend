import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/cosmic_avatar.dart';
import '../../../shared/widgets/cosmic_badge.dart';
import '../../../shared/widgets/cosmic_button.dart';
import '../../../shared/widgets/cosmic_card.dart';
import '../../../shared/widgets/cosmic_text_field.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/stitch_header.dart';
import '../../celestial_pass/providers/celestial_pass_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../models/astrologer_models.dart';
import '../providers/astrologer_provider.dart';

class AstrologerProfileScreen extends ConsumerStatefulWidget {
  const AstrologerProfileScreen({super.key, required this.astrologerId});

  final String astrologerId;

  @override
  ConsumerState<AstrologerProfileScreen> createState() =>
      _AstrologerProfileScreenState();
}

class _AstrologerProfileScreenState
    extends ConsumerState<AstrologerProfileScreen> {
  ConsultationMode _selectedMode = ConsultationMode.text;
  String _selectedSlot = 'Today, 07:30 PM IST';

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final list = ref
        .watch(astrologerProvider)
        .astrologers
        .where((a) => a.id == widget.astrologerId)
        .toList();
    if (list.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Astrologer')),
        body: const ErrorStateView(message: 'Astrologer profile not found.'),
      );
    }

    final a = list.first;
    final isWide = Responsive.of(context) != ScreenSize.mobile;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AdaptiveContainer(
        maxWidth: 980,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: ListView(
          children: [
            StitchPageHeader(
              backLabel: 'Back to Astrologers',
              onBack: () => context.pop(),
              title: a.name,
              subtitle: a.specialty,
              actions: [
                CosmicBadge(
                  label: '${Formatters.currencyInr(a.feePerSession)} / session',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CosmicCard(
              child: Row(
                children: [
                  CosmicAvatar(
                    initials: a.initials,
                    radius: 30,
                    isVerified: true,
                    showOnline: a.isAvailableNow,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                a.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (a.isAvailableNow)
                              CosmicBadge(
                                label: 'Available now',
                                color: c.success,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${a.experienceYears} yrs experience · ★ ${a.rating} (${a.consultationsCount} sessions) · ${a.languages.join(', ')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            CosmicCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(a.bio, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Services', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            LayoutBuilder(
              builder: (context, constraints) {
                final items = [
                  (
                    ConsultationMode.text,
                    'Text consultation',
                    'Private chat guidance',
                  ),
                  (
                    ConsultationMode.voice,
                    'Voice call',
                    '30-min private audio session',
                  ),
                  (
                    ConsultationMode.video,
                    'Video call',
                    'Live chart walk-through',
                  ),
                ];

                final cards = items.map((item) {
                  final selected = _selectedMode == item.$1;
                  return CosmicCard(
                    selected: selected,
                    onTap: () => setState(() => _selectedMode = item.$1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$3,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }).toList();

                if (constraints.maxWidth >= 600) {
                  return Row(
                    children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: cards[1]),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: cards[2]),
                    ],
                  );
                }

                return Column(
                  children: [
                    cards[0],
                    const SizedBox(height: 8),
                    cards[1],
                    const SizedBox(height: 8),
                    cards[2],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: isWide ? 1 : 0,
                  child: CosmicCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Availability this week',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              const [
                                'Today, 07:30 PM IST',
                                'Tomorrow, 11:00 AM IST',
                                'Tomorrow, 06:00 PM IST',
                              ].map((slot) {
                                final selected = _selectedSlot == slot;
                                return ChoiceChip(
                                  label: Text(slot),
                                  selected: selected,
                                  onSelected: (_) =>
                                      setState(() => _selectedSlot = slot),
                                );
                              }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: isWide ? AppSpacing.md : 0,
                  height: isWide ? 0 : AppSpacing.md,
                ),
                Expanded(
                  flex: isWide ? 1 : 0,
                  child: CosmicCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reviews',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        if (a.reviews.isEmpty)
                          Text(
                            'Verified client reviews will appear here.',
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else
                          ...a.reviews.map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        r.author,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall,
                                      ),
                                      Text(
                                        '★ ${r.rating} · ${r.dateLabel}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    r.comment,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CosmicButton(
                  label: 'Private Chat',
                  variant: CosmicButtonVariant.secondary,
                  compact: true,
                  onPressed: () =>
                      context.push(RoutePaths.astrologerConsultationPath(a.id)),
                ),
                const SizedBox(width: 10),
                CosmicButton(
                  label: 'Book consultation',
                  compact: true,
                  onPressed: () =>
                      context.push(RoutePaths.astrologerBookingPath(a.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AstrologerBookingScreen extends ConsumerStatefulWidget {
  const AstrologerBookingScreen({super.key, required this.astrologerId});

  final String astrologerId;

  @override
  ConsumerState<AstrologerBookingScreen> createState() =>
      _AstrologerBookingScreenState();
}

class _AstrologerBookingScreenState
    extends ConsumerState<AstrologerBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController(
    text: 'Kundali Milan & Marriage Timing',
  );
  int _step = 2; // 0=service, 1=slot, 2=review & pay
  String _selectedSlot = 'Today, 07:30 PM IST';
  ConsultationMode _mode = ConsultationMode.text;
  String _paymentMethod = 'Astromett Wallet';

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final astrologers = ref.watch(astrologerProvider).astrologers;
    final wallet = ref.watch(walletProvider);
    final pass = ref.watch(celestialPassProvider);
    final matches = astrologers
        .where((a) => a.id == widget.astrologerId)
        .toList();
    if (matches.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Book Consultation')),
        body: const ErrorStateView(message: 'Astrologer not found.'),
      );
    }
    final a = matches.first;
    final hasPassDiscount = pass.isActive && pass.isBillingAvailable;
    final effectiveFee = hasPassDiscount
        ? (a.feePerSession * 0.85).round()
        : a.feePerSession;

    const steps = [
      '1. Choose service',
      '2. Select slot',
      '3. Review & pay',
      '4. Confirmation',
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AdaptiveContainer(
        maxWidth: 860,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: ListView(
          children: [
            StitchPageHeader(
              backLabel: 'Back to Astrologers',
              onBack: () => context.pop(),
              title: 'Book Consultation',
              subtitle: '${a.name} · ${a.specialty}',
              actions: [
                CosmicBadge(label: Formatters.currencyInr(effectiveFee)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // 4-step horizontal stepper matching Stitch
            CosmicCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(steps.length, (i) {
                    final active = _step == i;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        color: active ? c.brandPrimary : c.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                          side: BorderSide(
                            color: active ? c.brandPrimary : c.borderSubtle,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                          onTap: i < 3 ? () => setState(() => _step = i) : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              steps[i],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: active ? Colors.white : c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: CosmicCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_step == 0) ...[
                          Text(
                            'Choose service',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SegmentedButton<ConsultationMode>(
                            segments: const [
                              ButtonSegment(
                                value: ConsultationMode.text,
                                label: Text('Text'),
                                icon: Icon(Icons.chat_outlined, size: 16),
                              ),
                              ButtonSegment(
                                value: ConsultationMode.voice,
                                label: Text('Voice'),
                                icon: Icon(Icons.call_outlined, size: 16),
                              ),
                              ButtonSegment(
                                value: ConsultationMode.video,
                                label: Text('Video'),
                                icon: Icon(Icons.videocam_outlined, size: 16),
                              ),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (v) =>
                                setState(() => _mode = v.first),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CosmicButton(
                              label: 'Continue to slot',
                              compact: true,
                              onPressed: () => setState(() => _step = 1),
                            ),
                          ),
                        ] else if (_step == 1) ...[
                          Text(
                            'Select time slot & focus',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                const [
                                  'Today, 07:30 PM IST',
                                  'Tomorrow, 11:00 AM IST',
                                  'Tomorrow, 06:00 PM IST',
                                ].map((slot) {
                                  return ChoiceChip(
                                    label: Text(slot),
                                    selected: _selectedSlot == slot,
                                    onSelected: (_) =>
                                        setState(() => _selectedSlot = slot),
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          CosmicTextField(
                            controller: _topicController,
                            label: 'Consultation Focus',
                            maxLines: 3,
                            validator: (v) =>
                                Validators.requiredField(v, label: 'Topic'),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CosmicButton(
                              label: 'Continue to Review & Pay',
                              compact: true,
                              onPressed: () => setState(() => _step = 2),
                            ),
                          ),
                        ] else ...[
                          Text(
                            'Review and pay',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SummaryRow(label: 'Astrologer', value: a.name),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            label: 'Service',
                            value:
                                '${_mode.name[0].toUpperCase()}${_mode.name.substring(1)} consultation (30 min)',
                          ),
                          const SizedBox(height: 8),
                          _SummaryRow(label: 'Slot', value: _selectedSlot),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            label: 'Session fee',
                            value: Formatters.currencyInr(a.feePerSession),
                          ),
                          if (hasPassDiscount) ...[
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: 'Celestial Pass (15% off)',
                              value:
                                  '-${Formatters.currencyInr(a.feePerSession - effectiveFee)}',
                            ),
                            const SizedBox(height: 8),
                            _SummaryRow(
                              label: 'Total payable',
                              value: Formatters.currencyInr(effectiveFee),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Divider(color: c.borderSubtle),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Cash balance used',
                            value: Formatters.currencyInr(
                              wallet.cashBalance,
                              includeDecimals: true,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: 'Promotional balance available',
                            value: Formatters.currencyInr(
                              wallet.promotionalBalance,
                              includeDecimals: true,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            initialValue: _paymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Payment Method',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Astromett Wallet',
                                child: Text('Astromett Wallet (Cash Balance)'),
                              ),
                              DropdownMenuItem(
                                value: 'UPI',
                                child: Text('UPI'),
                              ),
                              DropdownMenuItem(
                                value: 'Card',
                                child: Text('Card'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _paymentMethod = v);
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CosmicButton(
                              label:
                                  'Confirm & pay ${Formatters.currencyInr(effectiveFee)}',
                              compact: true,
                              onPressed: () {
                                if (!_formKey.currentState!.validate()) return;
                                final ok = ref
                                    .read(astrologerProvider.notifier)
                                    .createBooking(
                                      astrologer: a,
                                      slotLabel: _selectedSlot,
                                      topic: _topicController.text.trim(),
                                      mode: _mode,
                                      paymentMethod: _paymentMethod,
                                    );
                                if (!ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Insufficient Wallet cash balance. Add money or choose UPI/Card.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                context.pushReplacement(
                                  RoutePaths.astrologerConsultationPath(a.id),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

class AstrologerConsultationScreen extends ConsumerStatefulWidget {
  const AstrologerConsultationScreen({super.key, required this.astrologerId});

  final String astrologerId;

  @override
  ConsumerState<AstrologerConsultationScreen> createState() =>
      _AstrologerConsultationScreenState();
}

class _AstrologerConsultationScreenState
    extends ConsumerState<AstrologerConsultationScreen> {
  final _controller = TextEditingController();
  bool _shareBirthDetails = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    ref
        .read(astrologerProvider.notifier)
        .sendConsultationMessage(widget.astrologerId, _controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(astrologerProvider);
    final matches = state.astrologers
        .where((a) => a.id == widget.astrologerId)
        .toList();
    if (matches.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Consultation')),
        body: const ErrorStateView(message: 'Consultation room unavailable.'),
      );
    }

    final c = context.astroColors;
    final a = matches.first;
    final messages = state.messagesByAstrologer[a.id] ?? const [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AdaptiveContainer(
        maxWidth: 960,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: CosmicCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Consultation top header bar matching Stitch
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    CosmicAvatar(
                      initials: a.initials,
                      radius: 18,
                      isVerified: true,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${a.specialty} · Private Session',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Voice Consultation',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Voice call interface ready for ${a.name}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.call_outlined, size: 19),
                    ),
                    IconButton(
                      tooltip: 'Video Consultation',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Video call interface ready for ${a.name}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.videocam_outlined, size: 19),
                    ),
                    const SizedBox(width: 6),
                    CosmicButton(
                      label: 'End consultation',
                      variant: CosmicButtonVariant.dangerOutline,
                      compact: true,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
              Divider(color: c.borderSubtle),
              // Birth details consent bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 8,
                ),
                color: c.cardElevated.withValues(alpha: 0.45),
                child: Row(
                  children: [
                    Checkbox(
                      value: _shareBirthDetails,
                      onChanged: (v) =>
                          setState(() => _shareBirthDetails = v ?? false),
                    ),
                    const Expanded(
                      child: Text(
                        'Share my birth details with this astrologer',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                    CosmicButton(
                      label: 'Save',
                      compact: true,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _shareBirthDetails
                                  ? 'Birth details shared for this session.'
                                  : 'Birth details kept private.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Divider(color: c.borderSubtle),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final m = messages[index];
                    return Align(
                      alignment: m.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 440),
                        decoration: BoxDecoration(
                          color: m.isUser ? c.bubbleMe : c.bubblePeer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                m.text,
                                style: TextStyle(
                                  color: m.isUser
                                      ? c.bubbleMeText
                                      : c.bubblePeerText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatters.time12h(m.sentAt),
                              style: TextStyle(
                                fontSize: 10,
                                color: m.isUser ? Colors.white70 : c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _send,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
