import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../profile/providers/profile_photos_provider.dart';

class _AdminModuleItem {
  const _AdminModuleItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.category,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final String category;
}

/// Protected Admin Dashboard aligned strictly with the Astromett Home
/// visual design language (`EditorialTokens`, `#FAF8FD` / `#14111D` background,
/// crisp `#FFFFFF` cards with `1px outlineVariant`, Playfair Display serif
/// headings, `#33095D` primary purple accent, semantic status badges, and
/// honest empty telemetry placeholders without fake statistics).
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  static const List<_AdminModuleItem> _modules = [
    _AdminModuleItem(
      icon: Icons.people_outline_rounded,
      title: 'User Management',
      subtitle: 'Search members, account status, and safety actions',
      route: RoutePaths.adminUsers,
      category: 'People',
    ),
    _AdminModuleItem(
      icon: Icons.verified_user_outlined,
      title: 'Profile Verification',
      subtitle: 'Approve or reject identity & birth-chart badges',
      route: RoutePaths.adminVerification,
      category: 'Trust & Safety',
    ),
    _AdminModuleItem(
      icon: Icons.flag_outlined,
      title: 'User Reports',
      subtitle: 'Safety policy review and account escalations',
      route: RoutePaths.adminReports,
      category: 'Trust & Safety',
    ),
    _AdminModuleItem(
      icon: Icons.stars_outlined,
      title: 'Astrologer Management',
      subtitle: 'Review astrologer onboarding and consultation SLAs',
      route: RoutePaths.adminAstrologers,
      category: 'Partners',
    ),
    _AdminModuleItem(
      icon: Icons.shopping_bag_outlined,
      title: 'Products & Orders Management',
      subtitle: 'Catalogue inventory and fulfillment tracking',
      route: RoutePaths.adminOrders,
      category: 'Commerce',
    ),
    _AdminModuleItem(
      icon: Icons.payments_outlined,
      title: 'Payment Monitoring',
      subtitle: 'Wallet top-ups, refunds, and settlement audit',
      route: RoutePaths.adminPayments,
      category: 'Finance',
    ),
    _AdminModuleItem(
      icon: Icons.workspace_premium_outlined,
      title: 'Rewards Management',
      subtitle: 'Campaign rules, referral bonuses, and point caps',
      route: RoutePaths.adminRewards,
      category: 'Commerce',
    ),
    _AdminModuleItem(
      icon: Icons.article_outlined,
      title: 'Content Management',
      subtitle: 'Horoscopes, cosmic calendar & zodiac guides',
      route: RoutePaths.adminContent,
      category: 'Content',
    ),
    _AdminModuleItem(
      icon: Icons.analytics_outlined,
      title: 'Application Analytics',
      subtitle: 'Matchmaking conversion & engagement trends',
      route: RoutePaths.adminAnalytics,
      category: 'Telemetry',
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isDesktop = screen == ScreenSize.desktop;

    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final notifications = ref.watch(notificationsProvider);

    final filteredModules = _query.trim().isEmpty
        ? _modules
        : _modules.where((m) {
            final q = _query.trim().toLowerCase();
            return m.title.toLowerCase().contains(q) ||
                m.subtitle.toLowerCase().contains(q) ||
                m.category.toLowerCase().contains(q);
          }).toList();

    final horizontalPad = isMobile ? 16.0 : (isDesktop ? 32.0 : 24.0);
    final verticalPad = isMobile ? 20.0 : 24.0;

    final accessBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: t.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_outlined, size: 14, color: t.primary),
          const SizedBox(width: 5),
          Text('Admin Access', style: t.labelSm(t.primary)),
        ],
      ),
    );

    final bodyContent = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        verticalPad,
        horizontalPad,
        isMobile ? 28.0 : 40.0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isMobile) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Admin Dashboard', style: t.headlineLg(t.onSurface)),
                    accessBadge,
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Protected by role-based authorization (Section 5.15)',
                  style: t.bodySm(t.onSurfaceVariant),
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Administration Console',
                                style: t.bodySm(t.onSurfaceVariant),
                              ),
                              accessBadge,
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Admin Dashboard',
                            style: t.headlineLg(t.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Protected by role-based authorization (Section 5.15)',
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    EditorialTopUtilityStrip(
                      tokens: t,
                      showTokens: false,
                      showWallet: false,
                      showCart: false,
                      unreadNotificationsOverride: notifications.unreadCount,
                      userInitialsOverride: user.initials,
                      avatarBytesOverride: primaryPhoto?.bytes,
                      userNameOverride: user.fullName,
                      userSignOverride: 'Administrator',
                    ),
                  ],
                ),

              const SizedBox(height: 22),

              // 4 KPI Summary Cards (preserving exact empty '--' backend metrics)
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 4 : 2;
                  const gap = 14.0;
                  final tileW =
                      (constraints.maxWidth - (cols - 1) * gap) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(
                        width: tileW,
                        child: _AdminMetricTile(
                          tokens: t,
                          icon: Icons.groups_outlined,
                          label: 'Active Members',
                          value: '--',
                          statusLabel: 'Awaiting telemetry',
                          tone: _AdminTone.primary,
                        ),
                      ),
                      SizedBox(
                        width: tileW,
                        child: _AdminMetricTile(
                          tokens: t,
                          icon: Icons.verified_user_outlined,
                          label: 'Pending Verifications',
                          value: '--',
                          statusLabel: 'Queue synced',
                          tone: _AdminTone.warning,
                        ),
                      ),
                      SizedBox(
                        width: tileW,
                        child: _AdminMetricTile(
                          tokens: t,
                          icon: Icons.flag_outlined,
                          label: 'Open User Reports',
                          value: '--',
                          statusLabel: 'Moderation ready',
                          tone: _AdminTone.error,
                        ),
                      ),
                      SizedBox(
                        width: tileW,
                        child: _AdminMetricTile(
                          tokens: t,
                          icon: Icons.currency_rupee_rounded,
                          label: 'Monthly GMV',
                          value: '--',
                          statusLabel: 'Ledger ready',
                          tone: _AdminTone.success,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // Operations & Telemetry Empty Panel (Home-matched card language)
              EditorialSurfaceCard(
                tokens: t,
                radius: 24,
                backgroundColor: t.softSurface,
                hasShadow: false,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.bar_chart_rounded,
                        size: 20,
                        color: t.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Platform Telemetry & Recent Activity',
                            style: t.titleMd(t.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Live charts, verification SLAs, and audit events will display once connected to the FastAPI admin endpoints.',
                            style: t.bodySm(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Management Section Header + Search
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Management Console',
                    style: t.headlineMd(t.onSurface),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 300,
                    child: Material(
                      color: t.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: t.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 12, right: 6),
                            child: Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: t.onSurfaceVariant,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (v) => setState(() => _query = v),
                              style: t.bodySm(t.onSurface),
                              decoration: InputDecoration(
                                hintText: 'Filter management sections...',
                                hintStyle: t.bodySm(t.onSurfaceVariant),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                              icon: Icon(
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
              ),
              const SizedBox(height: 12),

              EditorialSurfaceCard(
                tokens: t,
                radius: 24,
                padding: EdgeInsets.zero,
                child: filteredModules.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No matching management sections for "$_query".',
                          textAlign: TextAlign.center,
                          style: t.bodyMd(t.onSurfaceVariant),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < filteredModules.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: t.outlineVariant),
                            _AdminNavTile(
                              tokens: t,
                              item: filteredModules[i],
                              onTap: () =>
                                  context.push(filteredModules[i].route),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: t.background,
      child: isMobile
          ? Column(
              children: [
                EditorialBrandTopBar(
                  tokens: t,
                  userInitials: user.initials,
                  avatarBytes: primaryPhoto?.bytes,
                ),
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }
}

/// Reusable Admin management list/table view styled with `EditorialTokens`,
/// search, status filter chips, semantic badges, and clean empty states.
class AdminSectionScreen extends StatefulWidget {
  const AdminSectionScreen({
    super.key,
    required this.title,
    required this.records,
  });

  final String title;
  final List<(String, String, String)> records;

  @override
  State<AdminSectionScreen> createState() => _AdminSectionScreenState();
}

class _AdminSectionScreenState extends State<AdminSectionScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final isMobile = Responsive.isMobile(context);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.admin);
      }
    }

    final statuses = <String>{
      'All',
      for (final r in widget.records)
        if (r.$3.trim().isNotEmpty) r.$3.trim(),
    }.toList();

    final filtered = widget.records.where((r) {
      if (_statusFilter != 'All' && r.$3.trim() != _statusFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return r.$1.toLowerCase().contains(q) ||
            r.$2.toLowerCase().contains(q) ||
            r.$3.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Admin Dashboard',
            onBack: goBack,
            title: widget.title,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${filtered.length} records',
                style: t.labelSm(t.primary, true),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.records.isNotEmpty) ...[
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: isMobile ? double.infinity : 320,
                              child: Material(
                                color: t.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(color: t.outlineVariant),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (v) => setState(() => _query = v),
                                  decoration: InputDecoration(
                                    hintText: 'Search ${widget.title}...',
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 18,
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final s in statuses)
                                  ChoiceChip(
                                    label: Text(s),
                                    selected: _statusFilter == s,
                                    onSelected: (_) =>
                                        setState(() => _statusFilter = s),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (filtered.isEmpty)
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: EditorialSurfaceCard(
                              tokens: t,
                              radius: 24,
                              backgroundColor: t.softSurface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 34,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: t.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.inbox_outlined,
                                      size: 24,
                                      color: t.secondary,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No records available yet.',
                                    textAlign: TextAlign.center,
                                    style: t.headlineSm(t.onSurface),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    widget.records.isEmpty
                                        ? 'Administrative records will populate from the protected backend API.'
                                        : 'No records matched your current filter criteria.',
                                    textAlign: TextAlign.center,
                                    style: t.bodyMd(t.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 18),
                                  ElevatedButton(
                                    onPressed: widget.records.isEmpty
                                        ? goBack
                                        : () {
                                            _searchCtrl.clear();
                                            setState(() {
                                              _query = '';
                                              _statusFilter = 'All';
                                            });
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: t.primary,
                                      foregroundColor: t.onPrimary,
                                      shape: const StadiumBorder(),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      widget.records.isEmpty
                                          ? 'Back to Dashboard'
                                          : 'Reset Filters',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        EditorialSurfaceCard(
                          tokens: t,
                          radius: 24,
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                if (i > 0)
                                  Divider(height: 1, color: t.outlineVariant),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              filtered[i].$1,
                                              style: t.titleMd(t.onSurface),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              filtered[i].$2,
                                              style: t.bodySm(
                                                t.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      _AdminStatusBadge(
                                        tokens: t,
                                        label: filtered[i].$3,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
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

enum _AdminTone { primary, success, warning, error }

class _AdminMetricTile extends StatelessWidget {
  const _AdminMetricTile({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.value,
    required this.statusLabel,
    required this.tone,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String label;
  final String value;
  final String statusLabel;
  final _AdminTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color iconBg, Color iconFg) = switch (tone) {
      _AdminTone.success => (
          tokens.isDark ? const Color(0xFF173626) : const Color(0xFFDCFCE7),
          tokens.isDark ? const Color(0xFF86EFAC) : const Color(0xFF14532D),
        ),
      _AdminTone.warning => (
          tokens.rewardTokenContainer,
          tokens.onRewardTokenContainer,
        ),
      _AdminTone.error => (tokens.errorContainer, tokens.onErrorContainer),
      _AdminTone.primary => (tokens.primaryContainer, tokens.primary),
    };

    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 17, color: iconFg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.bodySm(tokens.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: tokens.headlineMd(tokens.primary),
          ),
          const SizedBox(height: 2),
          Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.labelSm(tokens.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  const _AdminNavTile({
    required this.tokens,
    required this.item,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final _AdminModuleItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: tokens.softSurface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tokens.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(item.icon, size: 19, color: tokens.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: tokens.titleMd(tokens.onSurface)),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: tokens.bodySm(tokens.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.softSurface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: tokens.outlineVariant),
              ),
              child: Text(
                item.category,
                style: tokens.labelSm(tokens.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: tokens.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminStatusBadge extends StatelessWidget {
  const _AdminStatusBadge({required this.tokens, required this.label});

  final EditorialTokens tokens;
  final String label;

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();
    final (Color bg, Color fg) =
        (lower.contains('verified') ||
            lower.contains('approved') ||
            lower.contains('active') ||
            lower.contains('completed'))
        ? (
            tokens.isDark ? const Color(0xFF173626) : const Color(0xFFDCFCE7),
            tokens.isDark ? const Color(0xFF86EFAC) : const Color(0xFF14532D),
          )
        : (lower.contains('pending') ||
              lower.contains('review') ||
              lower.contains('warn'))
        ? (tokens.rewardTokenContainer, tokens.onRewardTokenContainer)
        : (lower.contains('reject') ||
              lower.contains('suspend') ||
              lower.contains('flag') ||
              lower.contains('fail') ||
              lower.contains('error'))
        ? (tokens.errorContainer, tokens.onErrorContainer)
        : (tokens.primaryContainer, tokens.primary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: tokens.labelSm(fg)),
    );
  }
}
