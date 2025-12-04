import 'package:flutter_riverpod/flutter_riverpod.dart';

class EmailValidatorNotifier extends Notifier<String?> {
  @override
  String? build() {
    return null;
  }

  String? validate(String? value) {
    if (value == null || value.isEmpty) {
      state = 'Please enter an email';
      return state;
    }
    final trimmedValue = value.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(trimmedValue)) {
      state = 'Please enter a valid email address';
      return state;
    }
    if (trimmedValue.length < 5) {
      state = 'Email is too short';
      return state;
    }
    if (trimmedValue.length > 254) {
      state = 'Email is too long';
      return state;
    }
    if (trimmedValue.contains('..') || trimmedValue.split('@').length != 2) {
      state = 'Invalid email format';
      return state;
    }
    state = null;
    return null;
  }

  void clearError() {
    state = null;
  }
}

final emailValidatorProvider =
    NotifierProvider<EmailValidatorNotifier, String?>(() {
      return EmailValidatorNotifier();
    });
