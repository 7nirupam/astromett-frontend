import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../models/app_enums.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/flash_onboarding_carousel.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialReferralCode});

  final String? initialReferralCode;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _introKey = 'astromett_flash_intro_dismissed';

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.user;
  bool _introDismissed = false;

  @override
  void initState() {
    super.initState();
    _loadIntroFlag();
  }

  Future<void> _loadIntroFlag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissed = prefs.getBool(_introKey) ?? false;
      if (mounted && dismissed) {
        setState(() => _introDismissed = true);
      }
    } catch (_) {}
  }

  Future<void> _setIntroDismissed(bool value) async {
    setState(() => _introDismissed = value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_introKey, value);
    } catch (_) {}
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authProvider.notifier)
        .login(
          identifier: _emailController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
        );
  }

  Future<void> _previewDemo() async {
    await ref
        .read(authProvider.notifier)
        .login(
          identifier: DemoProfileFixture.demoUser.email,
          password: 'DemoPreview1',
          role: _selectedRole,
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final isDesktop = Responsive.isDesktop(context);
    final refCode = widget.initialReferralCode?.trim() ?? '';

    final hero = (!_introDismissed || isDesktop)
        ? FlashOnboardingCarousel(
            tokens: t,
            compact: !isDesktop,
            onSkipIntro: (!isDesktop && !_introDismissed)
                ? () => _setIntroDismissed(true)
                : null,
          )
        : null;

    return AuthScaffold(
      title: 'Welcome back',
      subtitle:
          'Sign in to explore aligned profiles and private conversations.',
      leadingHero: hero,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_introDismissed && !isDesktop) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _setIntroDismissed(false),
                  icon: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: const Text('Show overview'),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text('Email or Mobile', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.alternate_email_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Email or mobile'),
            ),
            const SizedBox(height: 14),
            Text('Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Enter your password',
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(RoutePaths.forgotPassword),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 4),
            SegmentedButton<UserRole>(
              segments: const [
                ButtonSegment(
                  value: UserRole.user,
                  label: Text('Member'),
                  icon: Icon(Icons.person_outline_rounded, size: 16),
                ),
                ButtonSegment(
                  value: UserRole.admin,
                  label: Text('Admin'),
                  icon: Icon(Icons.admin_panel_settings_outlined, size: 16),
                ),
              ],
              selected: {_selectedRole},
              onSelectionChanged: (values) =>
                  setState(() => _selectedRole = values.first),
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
              child: Text(auth.isLoading ? 'Signing in...' : 'Sign In'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: auth.isLoading ? null : _previewDemo,
              style: OutlinedButton.styleFrom(
                backgroundColor: t.surface,
                foregroundColor: t.primary,
                side: BorderSide(color: t.outlineVariant),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Preview with Demo Profile'),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('New to Astromett?', style: t.bodyMd()),
                TextButton(
                  onPressed: () => context.push(
                    refCode.isNotEmpty
                        ? Uri(
                            path: RoutePaths.register,
                            queryParameters: {'ref': refCode},
                          ).toString()
                        : RoutePaths.register,
                  ),
                  child: const Text('Create Account'),
                ),
              ],
            ),
            const Divider(height: 22),
            TextButton.icon(
              onPressed: () => context.go(RoutePaths.astrologerLogin),
              icon: const Icon(Icons.auto_awesome_outlined, size: 17),
              label: const Text('Astrologer Partner Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}
