import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';

enum UserRole {
  student,
  teacher;

  /// Unknown values fall back to student (least privilege).
  static UserRole fromString(String? value) =>
      value == 'teacher' ? UserRole.teacher : UserRole.student;
}

class UserModel {
  final String uid;
  final String id; // university / staff ID
  final String name;
  final String email;
  final UserRole role;

  const UserModel({
    required this.uid,
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isTeacher => role == UserRole.teacher;

  static String _requireString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw AuthException(StringsManager.errorGeneric);
    }
    return value;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final rawRole = map['role'];
    if (rawRole != UserRole.student.name && rawRole != UserRole.teacher.name) {
      throw AuthException(StringsManager.errorGeneric);
    }
    return UserModel(
      uid: _requireString(map, 'uid'),
      id: _requireString(map, 'id'),
      name: _requireString(map, 'name'),
      email: _requireString(map, 'email'),
      role: rawRole == UserRole.teacher.name
          ? UserRole.teacher
          : UserRole.student,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'id': id,
    'name': name,
    'email': email,
    'role': role.name,
  };
}
