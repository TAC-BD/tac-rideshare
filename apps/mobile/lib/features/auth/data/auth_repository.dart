import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tac_app/core/constants/app_constants.dart';
import 'package:tac_app/core/network/app_exception.dart';
import 'package:tac_app/features/auth/domain/auth_user.dart';

/// Maps to the NestJS Auth module (`auth/register`, `auth/login`, `auth/password/*`).
/// An `ApiAuthRepository` on the shared Dio client slots in when the backend exists.
abstract interface class AuthRepository {
  Future<AuthUser> login({required String email, required String password});

  Future<AuthUser> register(SignUpData data);

  /// Always succeeds, even for unknown emails, so the response never reveals who has an account.
  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({required String email, required String newPassword});
}

/// The one account that exists in every fresh demo. Fictional.
abstract final class DemoAccount {
  static const email = 'demo@tac.ie';
  static const password = 'Demo@1234';
  static const user = AuthUser(firstName: 'Tega', lastName: 'Adeyemi', email: email, phone: '+353 87 123 4567');
}

class _Account {
  _Account(this.user, this.password);

  final AuthUser user;
  String password;
}

/// In-memory accounts for the POC. Nothing is stored on disk, so accounts created
/// here are gone when the app process restarts; the demo account is always there.
class MockAuthRepository implements AuthRepository {
  final _accounts = <String, _Account>{DemoAccount.email: _Account(DemoAccount.user, DemoAccount.password)};

  static String _key(String email) => email.trim().toLowerCase();

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    final account = _accounts[_key(email)];
    if (account == null || account.password != password) {
      throw const AppException('Incorrect email or password.');
    }
    return account.user;
  }

  @override
  Future<AuthUser> register(SignUpData data) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    final key = _key(data.email);
    if (_accounts.containsKey(key)) {
      throw const AppException('An account with this email already exists. Try logging in instead.');
    }
    final user = AuthUser(
      firstName: data.firstName.trim(),
      lastName: data.lastName.trim(),
      email: key,
      phone: data.phone,
    );
    _accounts[key] = _Account(user, data.password);
    return user;
  }

  @override
  Future<void> requestPasswordReset(String email) => Future<void>.delayed(AppConstants.mockLatency);

  @override
  Future<void> resetPassword({required String email, required String newPassword}) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    _accounts[_key(email)]?.password = newPassword;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => MockAuthRepository());
