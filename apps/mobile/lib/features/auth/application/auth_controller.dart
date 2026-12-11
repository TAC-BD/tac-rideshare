import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tac_app/features/auth/data/auth_repository.dart';
import 'package:tac_app/features/auth/domain/auth_user.dart';
import 'package:tac_app/features/booking/application/booking_providers.dart';
import 'package:tac_app/features/onboarding/application/session_controller.dart';
import 'package:tac_app/features/rides/application/rides_providers.dart';

/// Auth actions used by the login, sign-up, forgot-password and profile screens.
/// Failures surface as `AppException`; screens catch it and show the message.
class AuthController extends Notifier<void> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  void build() {}

  Future<void> login({required String email, required String password}) async {
    final user = await _repo.login(email: email, password: password);
    await ref.read(sessionProvider.notifier).signIn(user);
  }

  /// Creates the account and remembers the profile. The user is signed in after phone
  /// verification and location setup, not before.
  Future<void> signUp(SignUpData data) async {
    final user = await _repo.register(data);
    ref.read(sessionProvider.notifier).setProfile(user);
  }

  Future<void> requestPasswordReset(String email) => _repo.requestPasswordReset(email);

  Future<void> resetPassword({required String email, required String newPassword}) =>
      _repo.resetPassword(email: email, newPassword: newPassword);

  /// Clears the session and per-user data (bookings, search).
  Future<void> logout() async {
    await ref.read(sessionProvider.notifier).reset();
    ref
      ..invalidate(myBookingsProvider)
      ..invalidate(rideSearchProvider);
  }
}

final authControllerProvider = NotifierProvider<AuthController, void>(AuthController.new);
