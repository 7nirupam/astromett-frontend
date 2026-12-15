import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

class VerifyContactScreen extends ConsumerStatefulWidget {
  const VerifyContactScreen({super.key});

  @override
  ConsumerState<VerifyContactScreen> createState() =>
      _VerifyContactScreenState();
}

class _VerifyContactScreenState extends ConsumerState<VerifyContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier).verifyContact(_otpController.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);
    final target = auth.pendingVerificationTarget ?? 'your email or mobile';

    return AuthScaffold(
      title: 'Verify your contact',
      subtitle: 'Enter the verification code sent to $target.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Verification Code', style: t.labelMd()),
            const SizedBox(height: 6),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              style: t.monoMd(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.verified_user_outlined, size: 19),
              ),
              validator: (v) {
                final req = Validators.requiredField(
                  v,
                  label: 'Verification code',
                );
                if (req != null) return req;
                if (v!.trim().length < 4) return 'Enter at least 4 digits';
                return null;
              },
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
                auth.isLoading ? 'Verifying...' : 'Verify & Continue',
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification code resent.')),
                );
              },
              child: const Text('Resend Code'),
            ),
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
