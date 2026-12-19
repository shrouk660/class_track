import 'package:class_track/core/resources/strings_manager.dart';

abstract class Validators {
  static String? required(String? value) =>
      (value == null || value.trim().isEmpty)
          ? StringsManager.errorRequired
          : null;

  static String? universityId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return StringsManager.errorRequired;
    }
    return RegExp(r'^[A-Za-z0-9]{4,20}$').hasMatch(value.trim())
        ? null
        : StringsManager.errorInvalidId;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return StringsManager.errorRequired;
    }
    return RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(value.trim())
        ? null
        : StringsManager.errorInvalidEmail;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return StringsManager.errorRequired;
    final valid = value.length >= 8 &&
        RegExp(r'[A-Za-z]').hasMatch(value) &&
        RegExp(r'\d').hasMatch(value);
    return valid ? null : StringsManager.errorPasswordInvalid;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return StringsManager.errorRequired;
    return value == original ? null : StringsManager.errorPasswordsNotMatch;
  }
}