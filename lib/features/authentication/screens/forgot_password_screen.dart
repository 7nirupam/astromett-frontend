import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/theme/astromett_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.isAstrologerPortal = false});

  final bool isAstrologerPortal;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authProvider.notifier)
        .sendPasswordReset(_emailController.text.trim());
    if (ok && mounted) {
      setState(() => _sent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final auth = ref.watch(authProvider);

    final resetConfirmRoute = widget.isAstrologerPortal
        ? RoutePaths.astrologerResetPassword
        : RoutePaths.resetPassword;

    return AuthScaffold(
      showBack: true,
      title: widget.isAstrologerPortal
          ? 'Partner password reset'
          : 'Reset password',
      subtitle: 'Enter your registered email to receive reset instructions.',
      child: _sent
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.mark_email_read_outlined,
                  size: 42,
                  color: context.astroColors.success,
                ),
                const SizedBox(height: 14),
                Text(
                  'Reset instructions prepared for ${_emailController.text.trim()}.',
                  textAlign: TextAlign.center,
                  style: t.bodyLg(),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => context.push(resetConfirmRoute),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Enter Reset Code'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Sign In'),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Registered Email', style: t.labelMd()),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.email_outlined, size: 19),
                    ),
                    validator: Validators.email,
                  ),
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
                      auth.isLoading ? 'Sending...' : 'Send Reset Link',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.push(resetConfirmRoute),
                    child: const Text('Already have a reset code?'),
                  ),
                ],
              ),
            ),
    );
  }
}
