import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/data/repositories/auth_repository.dart';
import 'package:class_track/model/allowed_user_model.dart';
import 'package:class_track/model/user_model.dart';

/// Firebase-backed implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  @override
  Future<void> saveUser(UserModel myUser) {
    return FirebaseManager.saveUser(myUser);
  }

  @override
  Future<UserModel?> getUser(String uid) {
    return FirebaseManager.getUser(uid);
  }

  @override
  Future<UserModel?> getCurrentUser() {
    return FirebaseManager.getCurrentUser();
  }

  @override
  Future<AllowedUserModel?> getAllowedUser(String id) {
    return FirebaseManager.getAllowedUser(id);
  }

  @override
  Future<UserModel> login({
    required String id,
    required String password,
  }) {
    return FirebaseManager.login(id: id, password: password);
  }

  @override
  Future<UserModel> activate({
    required String name,
    required String id,
    required String email,
    required String password,
  }) {
    return FirebaseManager.activate(
      name: name,
      id: id,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendResetLink(String id) {
    return FirebaseManager.sendResetLink(id);
  }

  @override
  Future<void> logout() {
    return FirebaseManager.logout();
  }
}
