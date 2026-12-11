import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tac_app/core/constants/app_constants.dart';
import 'package:tac_app/core/storage/prefs.dart';
import 'package:tac_app/features/auth/domain/auth_user.dart';

class Session {
  const Session({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.area = '',
    this.onboarded = false,
  });

  final String firstName;
  final String lastName;
  final String email;

  /// Kept in memory only: a real number would come from the Auth module.
  final String phone;
  final String area;

  /// True once the user is signed in and has a home area. The router guard reads this.
  final bool onboarded;

  String get greetingName => firstName.isEmpty ? 'there' : firstName;

  String get fullName => '$firstName $lastName'.trim();

  String get initials => [firstName, lastName].where((p) => p.isNotEmpty).map((p) => p[0].toUpperCase()).join();

  Session copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? area,
    bool? onboarded,
  }) => Session(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    area: area ?? this.area,
    onboarded: onboarded ?? this.onboarded,
  );
}

/// The signed-in rider. Profile basics persist; the phone and password never do.
class SessionController extends Notifier<Session> {
  SharedPreferencesWithCache get _prefs => ref.read(sharedPrefsProvider);

  @override
  Session build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return Session(
      firstName: prefs.getString(PrefKeys.firstName) ?? '',
      lastName: prefs.getString(PrefKeys.lastName) ?? '',
      email: prefs.getString(PrefKeys.email) ?? '',
      area: prefs.getString(PrefKeys.area) ?? '',
      onboarded: prefs.getBool(PrefKeys.onboarded) ?? false,
    );
  }

  /// After Create account: remember the profile, but stay signed out until setup finishes.
  void setProfile(AuthUser user) =>
      state = state.copyWith(firstName: user.firstName, lastName: user.lastName, email: user.email, phone: user.phone);

  /// After Log in: full session straight away, with the default area if none is saved.
  Future<void> signIn(AuthUser user) async {
    setProfile(user);
    await completeOnboarding(area: state.area.isEmpty ? AppConstants.defaultArea : state.area);
  }

  Future<void> completeOnboarding({required String area}) async {
    await _prefs.setString(PrefKeys.firstName, state.firstName);
    await _prefs.setString(PrefKeys.lastName, state.lastName);
    await _prefs.setString(PrefKeys.email, state.email);
    await _prefs.setString(PrefKeys.area, area);
    await _prefs.setBool(PrefKeys.onboarded, true);
    state = state.copyWith(area: area, onboarded: true);
  }

  Future<void> reset() async {
    await _prefs.clear();
    state = const Session();
  }
}

final sessionProvider = NotifierProvider<SessionController, Session>(SessionController.new);
