import 'package:class_track/model/user_model.dart';

class AllowedUserModel {
  final String id;
  final UserRole role;
  final bool activated;
  final String? email;

  const AllowedUserModel({
    required this.id,
    required this.role,
    required this.activated,
    this.email,
  });

  factory AllowedUserModel.fromFireStore(String id, Map<String, dynamic>? data) {
    return AllowedUserModel(
      id: id,
      role: UserRole.fromString(data?['role'] as String?),
      activated: data?['activated'] == true,
      email: data?['email'] as String?,
    );
  }
}