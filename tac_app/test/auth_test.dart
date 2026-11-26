import 'package:flutter_test/flutter_test.dart';

import 'package:tac_app/core/network/app_exception.dart';
import 'package:tac_app/core/utils/validators.dart';
import 'package:tac_app/features/auth/data/auth_repository.dart';
import 'package:tac_app/features/auth/domain/auth_user.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('tega@'), isNotNull);
      expect(Validators.email('tega@tac'), isNotNull);
      expect(Validators.email(' tega@tac.ie '), isNull);
    });

    test('newPassword needs 8 chars, a letter and a number', () {
      expect(Validators.newPassword(''), isNotNull);
      expect(Validators.newPassword('Ab1'), isNotNull);
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
      expect(Validators.newPassword('Demo@1234'), isNull);
    });

    test('phone needs 7+ digits, ignoring spaces', () {
      expect(Validators.phone('12 345'), isNotNull);
      expect(Validators.phone('87 123 4567'), isNull);
    });

    test('sameAs compares against the current value', () {
      var other = 'abc';
      final validator = Validators.sameAs(() => other);
      expect(validator('abc'), isNull);
      other = 'xyz';
      expect(validator('abc'), isNotNull);
    });
  });

  group('MockAuthRepository', () {
    late MockAuthRepository repo;
    const data = SignUpData(
      firstName: 'Aine',
      lastName: 'Walsh',
      email: 'Aine@Example.ie',
      phone: '+353 86 555 0101',
      password: 'Secret123',
    );

    setUp(() => repo = MockAuthRepository());

    test('demo account can log in', () async {
      final user = await repo.login(email: DemoAccount.email, password: DemoAccount.password);
      expect(user.firstName, 'Tega');
    });

    test('wrong password is rejected with a generic message', () {
      expect(
        repo.login(email: DemoAccount.email, password: 'nope'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', 'Incorrect email or password.')),
      );
    });

    test('unknown email gets the same message as a wrong password', () {
      expect(
        repo.login(email: 'nobody@example.ie', password: 'Whatever1'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', 'Incorrect email or password.')),
      );
    });

    test('register then log in, email is case-insensitive', () async {
      await repo.register(data);
      final user = await repo.login(email: 'aine@example.ie', password: 'Secret123');
      expect(user.email, 'aine@example.ie');
    });

    test('registering the same email twice fails', () async {
      await repo.register(data);
      expect(repo.register(data), throwsA(isA<AppException>()));
    });

    test('reset changes the password', () async {
      await repo.resetPassword(email: DemoAccount.email, newPassword: 'Brand9New');
      expect(repo.login(email: DemoAccount.email, password: DemoAccount.password), throwsA(isA<AppException>()));
      expect((await repo.login(email: DemoAccount.email, password: 'Brand9New')).email, DemoAccount.email);
    });

    test('reset for an unknown email does not reveal that', () async {
      await repo.requestPasswordReset('nobody@example.ie');
      await repo.resetPassword(email: 'nobody@example.ie', newPassword: 'Brand9New');
    });
  });
}
