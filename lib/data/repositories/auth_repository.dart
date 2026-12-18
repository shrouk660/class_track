import 'package:class_track/model/allowed_user_model.dart';
import 'package:class_track/model/user_model.dart';

/// Contract for user authentication and profile operations.
abstract interface class AuthRepository {
  Future<void> saveUser(UserModel myUser);

  Future<UserModel?> getUser(String uid);

  Future<UserModel?> getCurrentUser();

  Future<AllowedUserModel?> getAllowedUser(String id);

  Future<UserModel> login({
    required String id,
    required String password,
  });

  Future<UserModel> activate({
    required String name,
    required String id,
    required String email,
    required String password,
  });

  Future<void> sendResetLink(String id);

  Future<void> logout();
}
