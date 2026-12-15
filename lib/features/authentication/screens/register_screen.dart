import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialReferralCode});

  final String? initialReferralCode;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  late final TextEditingController _referralController;

  @override
  void initState() {
    super.initState();
    _referralController = TextEditingController(
      text: widget.initialReferralCode?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authProvider.notifier)
        .register(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          referralCode: _referralController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);

    return AuthScaffold(
      showBack: true,
      title: 'Create your account',
      subtitle: 'Begin your private astrology-guided matchmaking journey.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Full Name', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: 'Full name'),
            ),
            const SizedBox(height: 14),
            Text('Email Address', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.email_outlined, size: 19),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            Text('Mobile Number', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: '+919820012345',
                prefixIcon: Icon(Icons.phone_outlined, size: 19),
              ),
              validator: Validators.phone,
            ),
            const SizedBox(height: 14),
            Text('Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: 14),
            Text('Confirm Password', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_reset_rounded, size: 19),
              ),
              validator: (v) =>
                  Validators.confirmPassword(v, _passwordController.text),
            ),
            const SizedBox(height: 14),
            Text('Referral Code (Optional)', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _referralController,
              textCapitalization: TextCapitalization.characters,
              style: t.monoMd(),
              decoration: const InputDecoration(
                hintText: 'Enter friend\'s referral code',
                prefixIcon: Icon(Icons.card_giftcard_outlined, size: 19),
              ),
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
                auth.isLoading
                    ? 'Creating account...'
                    : 'Continue to Verification',
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Already have an account? Sign In'),
            ),
          ],
        ),
      ),
    );
  }
}
