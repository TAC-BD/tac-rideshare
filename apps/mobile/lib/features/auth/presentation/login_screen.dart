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
import 'package:tac_app/core/widgets/password_field.dart';
import 'package:tac_app/core/widgets/primary_button.dart';
import 'package:tac_app/features/auth/application/auth_controller.dart';
import 'package:tac_app/features/auth/data/auth_repository.dart';

/// Log in with email and password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).login(email: _email.text, password: _password.text);
      if (mounted) context.go(AppRoutes.home);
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
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
            children: [
              Text('Welcome back', style: text.headlineSmall),
              Gap.h8,
              Text('Log in to find and book rides.', style: text.bodyLarge?.copyWith(color: AppColors.muted)),
              Gap.h24,
              _error == null ? const SizedBox.shrink() : ErrorBanner(_error!),
              TextFormField(
                controller: _email,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
                validator: Validators.email,
              ),
              Gap.h16,
              PasswordField(
                controller: _password,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.required(v, label: 'Password'),
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.forgot),
                  child: const Text('Forgot password?'),
                ),
              ),
              Gap.h8,
              const DemoNote('Demo account: ${DemoAccount.email} / ${DemoAccount.password}'),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomCta(
        children: [
          PrimaryButton(label: 'Log in', loading: _busy, onPressed: _submit),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.google),
            icon: const Icon(Icons.g_mobiledata, size: 28),
            label: const Text('Continue with Google'),
          ),
          TextButton(
            onPressed: () => context.pushReplacement(AppRoutes.signup),
            child: const Text('New to TAC? Create account'),
          ),
        ],
      ),
    );
  }
}
