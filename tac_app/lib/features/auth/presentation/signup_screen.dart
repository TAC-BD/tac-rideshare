import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tac_app/app/router/app_routes.dart';
import 'package:tac_app/app/theme/app_colors.dart';
import 'package:tac_app/core/constants/app_constants.dart';
import 'package:tac_app/core/constants/app_sizes.dart';
import 'package:tac_app/core/network/app_exception.dart';
import 'package:tac_app/core/utils/validators.dart';
import 'package:tac_app/core/widgets/bottom_cta.dart';
import 'package:tac_app/core/widgets/error_banner.dart';
import 'package:tac_app/core/widgets/password_field.dart';
import 'package:tac_app/core/widgets/primary_button.dart';
import 'package:tac_app/features/auth/application/auth_controller.dart';
import 'package:tac_app/features/auth/domain/auth_user.dart';

/// Create account: name, email, phone, password. Phone is verified on the next screen.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final valid = _formKey.currentState!.validate();
    setState(() => _showTermsError = !_acceptedTerms);
    if (!valid || !_acceptedTerms) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final phone = '+353 ${_phone.text.trim()}';
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signUp(
            SignUpData(
              firstName: _first.text,
              lastName: _last.text,
              email: _email.text,
              phone: phone,
              password: _password.text,
            ),
          );
      if (!mounted) return;
      setState(() => _busy = false);
      await context.push(AppRoutes.otp, extra: phone);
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
              Text('Create your account', style: text.headlineSmall),
              Gap.h8,
              Text(
                'Takes a minute. Drivers see your first name only.',
                style: text.bodyLarge?.copyWith(color: AppColors.muted),
              ),
              Gap.h24,
              _error == null ? const SizedBox.shrink() : ErrorBanner(_error!),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.s12,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.givenName],
                      decoration: const InputDecoration(labelText: 'First name'),
                      validator: (v) => Validators.required(v, label: 'First name'),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.familyName],
                      decoration: const InputDecoration(labelText: 'Last name'),
                      validator: (v) => Validators.required(v, label: 'Last name'),
                    ),
                  ),
                ],
              ),
              Gap.h16,
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
                validator: Validators.email,
              ),
              Gap.h16,
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AppConstants.maxPhoneDigits),
                ],
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '87 123 4567',
                  prefixText: '🇮🇪  +353  ',
                ),
                validator: Validators.phone,
              ),
              Gap.h16,
              PasswordField(
                controller: _password,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
              ),
              Gap.h4,
              Text(
                'At least ${AppConstants.minPasswordLength} characters, with a letter and a number.',
                style: text.bodySmall,
              ),
              Gap.h16,
              PasswordField(
                controller: _confirm,
                label: 'Confirm password',
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                validator: Validators.sameAs(() => _password.text),
                onSubmitted: (_) => _submit(),
              ),
              Gap.h8,
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _acceptedTerms,
                onChanged: (v) => setState(() {
                  _acceptedTerms = v ?? false;
                  _showTermsError = false;
                }),
                title: const Text('I agree to the Terms and Privacy Policy'),
                subtitle: _showTermsError
                    ? const Text('Please accept to continue', style: TextStyle(color: AppColors.error))
                    : null,
              ),
              Gap.h16,
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomCta(
        children: [
          PrimaryButton(label: 'Create account', loading: _busy, onPressed: _submit),
          TextButton(
            onPressed: () => context.pushReplacement(AppRoutes.login),
            child: const Text('Already have an account? Log in'),
          ),
        ],
      ),
    );
  }
}
