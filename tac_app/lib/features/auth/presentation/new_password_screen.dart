import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tac_app/app/router/app_routes.dart';
import 'package:tac_app/app/theme/app_colors.dart';
import 'package:tac_app/core/constants/app_constants.dart';
import 'package:tac_app/core/constants/app_sizes.dart';
import 'package:tac_app/core/network/app_exception.dart';
import 'package:tac_app/core/utils/toast.dart';
import 'package:tac_app/core/utils/validators.dart';
import 'package:tac_app/core/widgets/bottom_cta.dart';
import 'package:tac_app/core/widgets/error_banner.dart';
import 'package:tac_app/core/widgets/password_field.dart';
import 'package:tac_app/core/widgets/primary_button.dart';
import 'package:tac_app/features/auth/application/auth_controller.dart';

/// Forgot password, step 3: choose a new password, then go back to Log in.
class NewPasswordScreen extends ConsumerStatefulWidget {
  const NewPasswordScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).resetPassword(email: widget.email, newPassword: _password.text);
      showToast('Password updated. Log in with your new password.');
      if (mounted) context.go(AppRoutes.login);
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
              Text('Choose a new password', style: text.headlineSmall),
              Gap.h8,
              Text(
                'At least ${AppConstants.minPasswordLength} characters, with a letter and a number.',
                style: text.bodyLarge?.copyWith(color: AppColors.muted),
              ),
              Gap.h24,
              _error == null ? const SizedBox.shrink() : ErrorBanner(_error!),
              PasswordField(
                controller: _password,
                label: 'New password',
                autofocus: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
              ),
              Gap.h16,
              PasswordField(
                controller: _confirm,
                label: 'Confirm new password',
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                validator: Validators.sameAs(() => _password.text),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomCta(
        children: [PrimaryButton(label: 'Update password', loading: _busy, onPressed: _submit)],
      ),
    );
  }
}
