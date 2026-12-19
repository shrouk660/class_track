import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/data/repositories/auth_repository.dart';
import 'package:class_track/model/allowed_user_model.dart';
import 'package:class_track/model/user_model.dart';

/// In-memory fake implementation of [AuthRepository] for tests.
class FakeAuthRepository implements AuthRepository {
  int loginCallCount = 0;
  int activateCallCount = 0;
  int sendResetLinkCallCount = 0;
  int logoutCallCount = 0;

  UserModel? currentUser;
  AuthException? errorToThrow;

  @override
  Future<UserModel> login({
    required String id,
    required String password,
  }) async {
    loginCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    return currentUser ??
        UserModel(
          uid: 'uid-1',
          id: id,
          name: 'Test User',
          email: 'test@example.com',
          role: UserRole.student,
        );
  }

  @override
  Future<UserModel> activate({
    required String name,
    required String id,
    required String email,
    required String password,
  }) async {
    activateCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    return UserModel(
      uid: 'uid-1',
      id: id,
      name: name,
      email: email,
      role: UserRole.student,
    );
  }

  @override
  Future<void> sendResetLink(String id) async {
    sendResetLinkCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> logout() async {
    logoutCallCount++;
  }

  @override
  Future<AllowedUserModel?> getAllowedUser(String id) async => null;

  @override
  Future<UserModel?> getCurrentUser() async => currentUser;

  @override
  Future<UserModel?> getUser(String uid) async => currentUser;

  @override
  Future<void> saveUser(UserModel myUser) async {}
}
