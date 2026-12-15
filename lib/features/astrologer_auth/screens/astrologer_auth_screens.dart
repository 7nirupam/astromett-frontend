import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/network/api_config.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../models/app_enums.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/astromett_logo.dart';
import '../../../shared/widgets/cosmic_bottom_sheet.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../authentication/widgets/auth_scaffold.dart';

/// Dedicated Astrologer Partner Sign In screen completely separate from
/// customer Member login.
class AstrologerLoginScreen extends ConsumerStatefulWidget {
  const AstrologerLoginScreen({super.key});

  @override
  ConsumerState<AstrologerLoginScreen> createState() =>
      _AstrologerLoginScreenState();
}

class _AstrologerLoginScreenState extends ConsumerState<AstrologerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  VerificationStatus _previewStatus = VerificationStatus.verified;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier).loginAsAstrologer(
          identifier: _emailController.text.trim(),
          password: _passwordController.text,
          demoVerificationStatus: ApiConfig.useMockData ? _previewStatus : null,
        );
  }

  Future<void> _previewDemo() async {
    await ref.read(authProvider.notifier).loginAsAstrologer(
          identifier: DemoProfileFixture.demoUser.email,
          password: 'DemoPartner1',
          demoVerificationStatus: _previewStatus,
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);

    return AuthScaffold(
      title: 'Astrologer Partner Sign In',
      subtitle:
          'Separate practitioner portal for verified Vedic & astrology consultants.',
      leadingHero: EditorialSurfaceCard(
        tokens: t,
        radius: 24,
        backgroundColor: t.softSurface,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: t.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 15, color: t.primary),
                  const SizedBox(width: 6),
                  Text('Astrologer Partner Portal', style: t.labelMd(t.primary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Practitioner Access & Credential Verification',
              style: t.headlineMd(t.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              'Astrologer accounts are separated from member matchmaking profiles and verified via backend role claims and credential review.',
              style: t.bodyMd(t.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            _PortalFeaturePoint(
              tokens: t,
              icon: Icons.verified_user_outlined,
              label: 'Server-verified role & approval status enforcement',
            ),
            const SizedBox(height: 10),
            _PortalFeaturePoint(
              tokens: t,
              icon: Icons.calendar_today_outlined,
              label: 'Dedicated consultation & availability workspace',
            ),
            const SizedBox(height: 10),
            _PortalFeaturePoint(
              tokens: t,
              icon: Icons.lock_outline_rounded,
              label: 'Strict isolation from private member matchmaking data',
            ),
          ],
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: t.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('Partner Credentials', style: t.labelSm(t.primary)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Partner Email or Mobile', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'partner@astromett.com',
                prefixIcon: Icon(Icons.alternate_email_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Partner email or mobile'),
            ),
            const SizedBox(height: 14),
            Text('Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Enter partner password',
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(RoutePaths.astrologerForgotPassword),
                child: const Text('Forgot / Reset password?'),
              ),
            ),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 6),
              Text(auth.errorMessage!, style: t.bodySm(t.error)),
            ],
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: auth.isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: t.primary,
                foregroundColor: t.onPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
              ),
              child: Text(
                auth.isLoading ? 'Verifying access...' : 'Sign In to Partner Portal',
              ),
            ),
            if (ApiConfig.useMockData) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Offline Demo Preview State (Client Preview Only)',
                      style: t.labelSm(t.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final item in const [
                          (VerificationStatus.verified, 'Approved'),
                          (VerificationStatus.pending, 'Pending'),
                          (VerificationStatus.rejected, 'Rejected'),
                          (VerificationStatus.suspended, 'Suspended'),
                        ])
                          ChoiceChip(
                            label: Text(item.$2),
                            selected: _previewStatus == item.$1,
                            onSelected: (_) =>
                                setState(() => _previewStatus = item.$1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: auth.isLoading ? null : _previewDemo,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: t.surface,
                        foregroundColor: t.primary,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Preview Astrologer Session'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('New practitioner?', style: t.bodyMd()),
                TextButton(
                  onPressed: () => context.push(RoutePaths.astrologerRegister),
                  child: const Text('Apply as Astrologer'),
                ),
              ],
            ),
            const Divider(height: 20),
            TextButton.icon(
              onPressed: () => context.go(RoutePaths.login),
              icon: const Icon(Icons.person_outline_rounded, size: 17),
              label: const Text('Member Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalFeaturePoint extends StatelessWidget {
  const _PortalFeaturePoint({
    required this.tokens,
    required this.icon,
    required this.label,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: tokens.secondary),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: tokens.bodySm(tokens.onSurface))),
      ],
    );
  }
}

/// Dedicated Astrologer Partner Application / Registration form.
class AstrologerRegisterScreen extends ConsumerStatefulWidget {
  const AstrologerRegisterScreen({super.key});

  @override
  ConsumerState<AstrologerRegisterScreen> createState() =>
      _AstrologerRegisterScreenState();
}

class _AstrologerRegisterScreenState
    extends ConsumerState<AstrologerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _languagesCtrl = TextEditingController(text: 'Hindi, English');
  final _experienceCtrl = TextEditingController(text: '3');
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _specialty = 'Vedic Astrology';

  static const _specialties = [
    'Vedic Astrology',
    'Kundali Matching',
    'KP Astrology',
    'Numerology',
    'Tarot',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _languagesCtrl.dispose();
    _experienceCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final exp = int.tryParse(_experienceCtrl.text.trim()) ?? 1;
    await ref.read(authProvider.notifier).registerAsAstrologer(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          password: _passwordCtrl.text,
          specialty: _specialty,
          languages: _languagesCtrl.text.trim(),
          experienceYears: exp.clamp(0, 60),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);

    return AuthScaffold(
      showBack: true,
      title: 'Apply as an Astrologer',
      subtitle:
          'Submit your partner credentials. Accounts enter pending review until approved by Astromett administration.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Full Name', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Full name'),
            ),
            const SizedBox(height: 12),
            Text('Email Address', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.email_outlined, size: 19),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 12),
            Text('Mobile Number', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: '+919820012345',
                prefixIcon: Icon(Icons.phone_outlined, size: 19),
              ),
              validator: Validators.phone,
            ),
            const SizedBox(height: 12),
            Text('Primary Specialization', style: t.labelMd()),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _specialty,
              items: _specialties
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _specialty = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Languages', style: t.labelMd()),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _languagesCtrl,
                        validator: (v) =>
                            Validators.requiredField(v, label: 'Languages'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Years Exp.', style: t.labelMd()),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _experienceCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            Validators.requiredField(v, label: 'Experience'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 12),
            Text('Confirm Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_reset_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.confirmPassword(v, _passwordCtrl.text),
            ),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(auth.errorMessage!, style: t.bodySm(t.error)),
            ],
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: auth.isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: t.primary,
                foregroundColor: t.onPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
              ),
              child: Text(
                auth.isLoading
                    ? 'Submitting application...'
                    : 'Verify Contact & Apply',
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go(RoutePaths.astrologerLogin),
              child: const Text('Already registered? Partner Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Password Reset confirmation screen for both Customer & Astrologer flows.
class PasswordResetConfirmScreen extends ConsumerStatefulWidget {
  const PasswordResetConfirmScreen({
    super.key,
    this.isAstrologerPortal = false,
  });

  final bool isAstrologerPortal;

  @override
  ConsumerState<PasswordResetConfirmScreen> createState() =>
      _PasswordResetConfirmScreenState();
}

class _PasswordResetConfirmScreenState
    extends ConsumerState<PasswordResetConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tokenCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _completed = false;

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).confirmPasswordReset(
          resetToken: _tokenCtrl.text.trim(),
          newPassword: _passwordCtrl.text,
        );
    if (ok && mounted) {
      setState(() => _completed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final backRoute = widget.isAstrologerPortal
        ? RoutePaths.astrologerLogin
        : RoutePaths.login;

    return AuthScaffold(
      showBack: true,
      title: widget.isAstrologerPortal
          ? 'Partner Password Reset'
          : 'Confirm Password Reset',
      subtitle:
          'Enter the verification code sent to your email along with your new password.',
      child: _completed
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 44,
                  color: const Color(0xFF15803D),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your password has been updated.',
                  textAlign: TextAlign.center,
                  style: t.headlineSm(t.onSurface),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => context.go(backRoute),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Return to Sign In'),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Reset Code', style: t.labelMd()),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _tokenCtrl,
                    style: t.monoMd(),
                    decoration: const InputDecoration(
                      hintText: 'Enter code from email',
                      prefixIcon: Icon(Icons.key_outlined, size: 19),
                    ),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Reset code'),
                  ),
                  const SizedBox(height: 12),
                  Text('New Password', style: t.labelMd()),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
                    ),
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 12),
                  Text('Confirm New Password', style: t.labelMd()),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _confirmCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lock_reset_rounded, size: 19),
                    ),
                    validator: (v) =>
                        Validators.confirmPassword(v, _passwordCtrl.text),
                  ),
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(auth.errorMessage!, style: t.bodySm(t.error)),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.primary,
                      foregroundColor: t.onPrimary,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      auth.isLoading ? 'Updating...' : 'Reset Password',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Restricted gate screen shown to Astrologers whose verification status is
/// pending, rejected, suspended, or unverified.
class AstrologerApprovalStatusScreen extends ConsumerWidget {
  const AstrologerApprovalStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser;
    final status = user?.verificationStatus ?? VerificationStatus.pending;

    final (IconData icon, String badge, String headline, String detail, Color badgeBg, Color badgeFg) =
        switch (status) {
      VerificationStatus.rejected => (
          Icons.cancel_outlined,
          'Rejected',
          'Application Not Approved',
          auth.accountStatusNote ??
              'Your credential review did not meet onboarding requirements. Reach out to Astromett partner support for appeal guidance.',
          t.errorContainer,
          t.onErrorContainer,
        ),
      VerificationStatus.suspended => (
          Icons.pause_circle_outline_rounded,
          'Suspended',
          'Partner Account Suspended',
          auth.accountStatusNote ??
              'Consultation privileges on this account are currently suspended pending compliance review.',
          t.errorContainer,
          t.onErrorContainer,
        ),
      VerificationStatus.unverified => (
          Icons.mark_email_unread_outlined,
          'Unverified',
          'Verification Incomplete',
          auth.accountStatusNote ??
              'Please verify your partner contact details before consultation tools unlock.',
          t.rewardTokenContainer,
          t.onRewardTokenContainer,
        ),
      _ => (
          Icons.hourglass_top_rounded,
          'Pending Approval',
          'Application Under Review',
          auth.accountStatusNote ??
              'Our team is verifying your astrology credentials. Partner consultation features remain locked until backend approval.',
          t.primaryContainer,
          t.primary,
        ),
    };

    return ColoredBox(
      color: t.background,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: EditorialSurfaceCard(
              tokens: t,
              radius: 24,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AstromettLogo(size: 40),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(badge, style: t.labelMd(badgeFg)),
                  ),
                  const SizedBox(height: 16),
                  Icon(icon, size: 42, color: badgeFg),
                  const SizedBox(height: 12),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: t.headlineMd(t.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: t.bodyMd(t.onSurfaceVariant),
                  ),
                  if (auth.astrologerSpecialty != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.softSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.outlineVariant),
                      ),
                      child: Text(
                        'Submitted specialization: ${auth.astrologerSpecialty}'
                        '${auth.astrologerExperienceYears != null ? ' · ${auth.astrologerExperienceYears} yrs experience' : ''}',
                        textAlign: TextAlign.center,
                        style: t.bodySm(t.onSurface),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  if (status == VerificationStatus.rejected) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) {
                            context.go(RoutePaths.astrologerRegister);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: t.primary,
                          foregroundColor: t.onPrimary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: const Text('Submit New Application'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          context.go(RoutePaths.astrologerLogin);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: t.softSurface,
                        foregroundColor: t.onSurface,
                        side: BorderSide(color: t.outlineVariant),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Protected Astrologer-only landing workspace (/astrologer/portal).
/// Strictly separated from customer matchmaking Home/Discover/Chat routes.
/// Displays honest backend-pending states instead of fabricating a custom
/// astrologer dashboard without supplied Stitch specs or backend endpoints.
class AstrologerPortalScreen extends ConsumerStatefulWidget {
  const AstrologerPortalScreen({super.key});

  @override
  ConsumerState<AstrologerPortalScreen> createState() =>
      _AstrologerPortalScreenState();
}

class _AstrologerPortalScreenState
    extends ConsumerState<AstrologerPortalScreen> {
  int _selectedSection = 0;

  static const _sections = [
    (
      label: 'Profile Management',
      icon: Icons.badge_outlined,
      subtitle:
          'Manage public bio, consultation languages, and verified credentials.',
    ),
    (
      label: 'Availability',
      icon: Icons.calendar_today_outlined,
      subtitle: 'Configure weekly consultation slots and active online windows.',
    ),
    (
      label: 'Bookings',
      icon: Icons.event_note_outlined,
      subtitle: 'Review upcoming scheduled consultation bookings.',
    ),
    (
      label: 'Consultations',
      icon: Icons.forum_outlined,
      subtitle: 'Active text, voice, and video customer sessions.',
    ),
    (
      label: 'Earnings & Wallet',
      icon: Icons.account_balance_wallet_outlined,
      subtitle: 'Server-verified consultation payouts and settlement ledger.',
    ),
    (
      label: 'Verification & Account',
      icon: Icons.verified_user_outlined,
      subtitle: 'Credential status, security, and partner session controls.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser;
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isDesktop = screen == ScreenSize.desktop;

    final current = _sections[_selectedSection];

    final sidebar = Container(
      width: isDesktop ? 240 : 76,
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(right: BorderSide(color: t.outlineVariant)),
      ),
      padding: EdgeInsets.all(isDesktop ? 14 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: isDesktop
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              const AstromettLogo(size: 34),
              if (isDesktop) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Astromett', style: t.headlineSm(t.primary)),
                      Text(
                        'Partner Portal',
                        style: t.labelSm(t.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              children: [
                for (var i = 0; i < _sections.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: _selectedSection == i
                          ? t.primaryContainer
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() => _selectedSection = i),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 14 : 8,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisAlignment: isDesktop
                                ? MainAxisAlignment.start
                                : MainAxisAlignment.center,
                            children: [
                              Icon(
                                _sections[i].icon,
                                size: 20,
                                color: _selectedSection == i
                                    ? t.primary
                                    : t.onSurfaceVariant,
                              ),
                              if (isDesktop) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _sections[i].label,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.labelLg(
                                      _selectedSection == i
                                          ? t.primary
                                          : t.onSurfaceVariant,
                                    ),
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
          Divider(color: t.outlineVariant),
          Row(
            mainAxisAlignment: isDesktop
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.center,
            children: [
              if (isDesktop)
                Expanded(
                  child: Text(
                    user?.fullName ?? 'Astrologer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelMd(t.onSurface),
                  ),
                ),
              IconButton(
                tooltip: 'Appearance & Theme',
                onPressed: () => showThemeSelectorSheet(context),
                icon: Icon(
                  t.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 18,
                  color: t.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final mainWorkspace = SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 28),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Verified Astrologer',
                                style: t.labelSm(const Color(0xFF14532D)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(current.label, style: t.headlineLg(t.onSurface)),
                        const SizedBox(height: 2),
                        Text(current.subtitle, style: t.bodyMd(t.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) {
                        context.go(RoutePaths.astrologerLogin);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: t.surface,
                      foregroundColor: t.onSurface,
                      side: BorderSide(color: t.outlineVariant),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 17),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
              if (isMobile) ...[
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _sections.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_sections[i].label),
                            selected: _selectedSection == i,
                            onSelected: (_) =>
                                setState(() => _selectedSection = i),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              EditorialSurfaceCard(
                tokens: t,
                radius: 24,
                backgroundColor: t.softSurface,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: t.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(current.icon, size: 22, color: t.primary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${current.label} — Backend & UI Spec Pending',
                                style: t.titleMd(t.onSurface),
                              ),
                              Text(
                                'Signed in as ${user?.email ?? ''}',
                                style: t.bodySm(t.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'This dedicated Astrologer Workspace enforces strict role separation from member matchmaking screens. No Astrologer Dashboard Stitch layout or backend partner APIs are connected yet; live bookings, schedules, and earnings will populate here once approved and wired.',
                      style: t.bodyMd(t.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: t.background,
      appBar: isMobile
          ? AppBar(
              backgroundColor: t.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              title: Row(
                children: [
                  const AstromettLogo(size: 28),
                  const SizedBox(width: 8),
                  Text('Partner Portal', style: t.headlineSm(t.primary)),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Appearance & Theme',
                  onPressed: () => showThemeSelectorSheet(context),
                  icon: Icon(
                    t.isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 19,
                  ),
                ),
              ],
            )
          : null,
      body: Row(
        children: [
          if (!isMobile) sidebar,
          Expanded(child: SafeArea(top: !isMobile, child: mainWorkspace)),
        ],
      ),
    );
  }
}
