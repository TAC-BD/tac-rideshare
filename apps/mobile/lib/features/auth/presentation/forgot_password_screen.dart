import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tac_app/app/router/app_routes.dart';
import 'package:tac_app/app/theme/app_colors.dart';
import 'package:tac_app/core/constants/app_sizes.dart';
import 'package:tac_app/core/network/app_exception.dart';
import 'package:tac_app/core/utils/validators.dart';
import 'package:tac_app/core/widgets/bottom_cta.dart';
import 'package:tac_app/core/widgets/demo_badge.dart';
import 'package:tac_app/core/widgets/error_banner.dart';
import 'package:tac_app/core/widgets/primary_button.dart';
import 'package:tac_app/features/auth/application/auth_controller.dart';

/// Forgot password, step 1: ask for the account email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    try {
      await ref.read(authControllerProvider.notifier).requestPasswordReset(email);
      if (!mounted) return;
      setState(() => _busy = false);
      await context.push(AppRoutes.forgotVerify, extra: email);
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
          children: [
            Text('Forgot your password?', style: text.headlineSmall),
            Gap.h8,
            Text(
              "Enter the email you signed up with and we'll send you a code to reset it.",
              style: text.bodyLarge?.copyWith(color: AppColors.muted),
            ),
            Gap.h24,
            _error == null ? const SizedBox.shrink() : ErrorBanner(_error!),
            TextFormField(
              controller: _email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
              validator: Validators.email,
              onFieldSubmitted: (_) => _submit(),
            ),
            Gap.h16,
            const DemoNote('Demo: no email is sent. Any 4-digit code works on the next screen.'),
          ],
        ),
      ),
      bottomNavigationBar: BottomCta(
        children: [PrimaryButton(label: 'Send code', loading: _busy, onPressed: _submit)],
      ),
    );
  }
}
