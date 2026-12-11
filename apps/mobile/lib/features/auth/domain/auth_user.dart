/// The signed-in rider's profile.
class AuthUser {
  const AuthUser({required this.firstName, required this.lastName, required this.email, required this.phone});

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
}

/// What the Create account form submits.
class SignUpData {
  const SignUpData({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String password;
}
