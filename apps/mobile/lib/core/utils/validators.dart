import 'package:flutter/material.dart';

import 'package:tac_app/core/constants/app_constants.dart';

/// Form validators. Each returns an error message, or null when the value is fine.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _letter = RegExp('[A-Za-z]');
  static final _digit = RegExp(r'\d');

  static String? required(String? value, {String label = 'This field'}) =>
      (value ?? '').trim().isEmpty ? '$label is required' : null;

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    return _email.hasMatch(v) ? null : 'Enter a valid email address';
  }

  /// Rules for choosing a password (sign up, reset). Login only checks it is not empty.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < AppConstants.minPasswordLength) {
      return 'Use at least ${AppConstants.minPasswordLength} characters';
    }
    if (!v.contains(_letter) || !v.contains(_digit)) return 'Include a letter and a number';
    return null;
  }

  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Phone number is required';
    return digits.length >= AppConstants.minPhoneDigits ? null : 'Enter a valid phone number';
  }

  /// Checks a confirmation field against another field's current value.
  static FormFieldValidator<String> sameAs(ValueGetter<String> other, {String message = 'Passwords do not match'}) =>
      (value) => value == other() ? null : message;
}
