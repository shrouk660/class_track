import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../model/allowed_user_model.dart';
import '../../../model/user_model.dart';

class FirebaseManager {
  // ------------------------------------------------------------ collections
  static CollectionReference<UserModel> getUserCollection() {
    var collection =
    FirebaseFirestore.instance.collection('users').withConverter<UserModel>(
      fromFirestore: (snapshot, options) {
        final data = snapshot.data();
        if (data == null) {
          throw AuthException(StringsManager.errorGeneric);
        }
        return UserModel.fromMap(data);
      },
      toFirestore: (user, options) {
        return user.toMap();
      },
    );
    return collection;
  }

  static CollectionReference<AllowedUserModel> getAllowedUsersCollection() {
    var collection = FirebaseFirestore.instance
        .collection('allowed_users')
        .withConverter<AllowedUserModel>(
      fromFirestore: (snapshot, options) {
        Map<String, dynamic>? data = snapshot.data();
        return AllowedUserModel.fromFireStore(snapshot.id, data);
      },
      // allowed_users is never written as a whole from the app
      toFirestore: (value, options) => {},
    );
    return collection;
  }

  // ------------------------------------------------------------------ users
  static Future<void> saveUser(UserModel myUser) {
    var collection = getUserCollection();
    var doc = collection.doc(myUser.uid);
    return doc.set(myUser);
  }

  static Future<UserModel?> getUser(String uid) async {
    var collection = getUserCollection();
    var doc = collection.doc(uid);
    var snapshot = await doc.get();
    if (!snapshot.exists) return null;
    return snapshot.data();
  }

  static Future<UserModel?> getCurrentUser() async {
    var uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return getUser(uid);
  }

  // ---------------------------------------------------------- allowed users
  static Future<AllowedUserModel?> getAllowedUser(String id) async {
    var collection = getAllowedUsersCollection();
    var doc = collection.doc(id);
    var snapshot = await doc.get();
    return snapshot.data();
  }

  // ------------------------------------------------------------------ login
  static Future<UserModel> login({
    required String id,
    required String password,
  }) async {
    try {
      var allowed = await getAllowedUser(id);
      if (allowed == null) {
        throw AuthException(StringsManager.errorInvalidCredential);
      }
      if (!allowed.activated || allowed.email == null) {
        throw AuthException(StringsManager.errorIdNotActivated);
      }

      var credential =
      await auth.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: allowed.email!,
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        await logout();
        throw AuthException(StringsManager.errorGeneric);
      }

      final UserModel? user;
      try {
        user = await getUser(uid);
      } catch (_) {
        try {
          await logout();
        } catch (_) {}
        rethrow;
      }

      if (user == null) {
        await logout();
        throw AuthException(StringsManager.errorInvalidCredential);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('role', user.role.name);
      return user;
    } on auth.FirebaseAuthException catch (e) {
      throw AuthException(_authMessage(e));
    } on FirebaseException catch (_) {
      throw AuthException(StringsManager.errorGeneric);
    }
  }

  // --------------------------------------------------------------- activate
  static Future<UserModel> activate({
    required String name,
    required String id,
    required String email,
    required String password,
  }) async {
    try {
      var allowed = await getAllowedUser(id);
      if (allowed == null) {
        throw AuthException(StringsManager.errorIdNotRegistered);
      }
      if (allowed.activated) {
        throw AuthException(StringsManager.errorIdAlreadyActivated);
      }

      var credential =
      await auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final createdUser = credential.user!;

      // The role comes from allowed_users, never from the user.
      var user = UserModel(
        uid: createdUser.uid,
        id: id,
        name: name,
        email: email,
        role: allowed.role,
      );

      try {
        var batch = FirebaseFirestore.instance.batch();
        batch.update(getAllowedUsersCollection().doc(id), {
          'activated': true,
          'email': email,
          'uid': user.uid,
          'name': name,
        });
        batch.set(getUserCollection().doc(user.uid), user);
        await batch.commit();
      } catch (_) {
        // Roll back the Auth user if the Firestore batch fails so the email
        // is not left orphaned in Auth while allowed_users stays unactivated.
        try {
          await createdUser.delete();
        } catch (_) {
          try {
            await logout();
          } catch (_) {}
        }
        throw AuthException(StringsManager.errorGeneric);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('role', user.role.name);
      return user;
    } on auth.FirebaseAuthException catch (e) {
      throw AuthException(_authMessage(e));
    } on FirebaseException catch (_) {
      throw AuthException(StringsManager.errorGeneric);
    }
  }

  // ------------------------------------------------------------ reset link
  static Future<void> sendResetLink(String id) async {
    try {
      var allowed = await getAllowedUser(id);
      if (allowed == null) {
        throw AuthException(StringsManager.errorIdNotFound);
      }
      if (!allowed.activated || allowed.email == null) {
        throw AuthException(StringsManager.errorIdNotActivated);
      }
      await auth.FirebaseAuth.instance
          .sendPasswordResetEmail(email: allowed.email!);
    } on auth.FirebaseAuthException catch (e) {
      throw AuthException(_authMessage(e));
    } on FirebaseException catch (_) {
      throw AuthException(StringsManager.errorGeneric);
    }
  }

  // ----------------------------------------------------------------- logout
  static Future<void> logout() async {
    await auth.FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('role');
  }

  // ----------------------------------------------------------------- errors
  static String _authMessage(auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return StringsManager.errorInvalidCredential;
      case 'email-already-in-use':
        return StringsManager.errorEmailInUse;
      case 'weak-password':
        return StringsManager.errorPasswordInvalid;
      case 'network-request-failed':
        return StringsManager.errorNetwork;
      default:
        return StringsManager.errorGeneric;
    }
  }
}