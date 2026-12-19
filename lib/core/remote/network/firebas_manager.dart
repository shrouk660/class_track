import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../model/allowed_user_model.dart';
import '../../../model/attendance_record_model.dart';
import '../../../model/attendance_session_model.dart';
import '../../../model/class_model.dart';
import '../../../model/enrollment_model.dart';
import '../../../model/join_code_model.dart';
import '../../../model/quiz_model.dart';
import '../../../model/session_quiz_model.dart';
import '../../../model/session_status_model.dart';
import '../../../model/user_model.dart';
import '../../utils/quiz_scoring.dart';

class FirebaseManager {
  // ------------------------------------------------ collections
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

  static CollectionReference<ClassModel> getClassesCollection() {
    return FirebaseFirestore.instance
        .collection('classes')
        .withConverter<ClassModel>(
      fromFirestore: (snapshot, options) {
        final data = snapshot.data();
        if (data == null) {
          throw AuthException(StringsManager.errorGeneric);
        }
        return ClassModel.fromMap(snapshot.id, data);
      },
      toFirestore: (classModel, options) => classModel.toMap(),
    );
  }

  // ---------------------------------------------------- users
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

  // ----------------------------------------------- allowed users
  static Future<AllowedUserModel?> getAllowedUser(String id) async {
    var collection = getAllowedUsersCollection();
    var doc = collection.doc(id);
    var snapshot = await doc.get();
    return snapshot.data();
  }

  // ------------------------------------------------ login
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
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // ----------------------------------------------- activate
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
      final normalizedEmail = email.trim().toLowerCase();
      var credential =
      await auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final createdUser = credential.user!;
      var user = UserModel(
        uid: createdUser.uid,
        id: id,
        name: name,
        email: normalizedEmail,
        role: allowed.role,
      );
      try {
        var batch = FirebaseFirestore.instance.batch();
        batch.update(getAllowedUsersCollection().doc(id), {
          'activated': true,
          'email': normalizedEmail,
          'uid': user.uid,
          'name': name,
        });
        batch.set(getUserCollection().doc(user.uid), user);
        await batch.commit();
      } catch (_) {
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
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // ---------------------------------------------------- reset link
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
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // -------------------------------------------------------- logout
  static Future<void> logout() async {
    await auth.FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('role');
  }

  // -------------------------------------------------------- classes
  static Future<List<ClassModel>> getTeacherClasses(String teacherId) async {
    try {
      final snapshot = await getClassesCollection()
          .where('teacherId', isEqualTo: teacherId)
          .get();
      final classes = snapshot.docs.map((doc) => doc.data()).toList();
      classes.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return classes;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ---------------------------------------------------- create class
  static Future<ClassModel> createClass({
    required String name,
    required String semester,
    required String joinCode,
  }) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final user = await getCurrentUser();
      if (user == null) {
        throw AuthException(StringsManager.errorGeneric);
      }
      final doc = getClassesCollection().doc();
      final classModel = ClassModel(
        id: doc.id,
        name: name.trim(),
        semester: semester.trim(),
        joinCode: joinCode,
        teacherId: uid,
        studentCount: 0,
      );
      final normalizedCode = joinCode.trim().toUpperCase();
      final batch = FirebaseFirestore.instance.batch();
      batch.set(doc, classModel);
      batch.set(
        FirebaseFirestore.instance.collection('join_codes').doc(normalizedCode),
        {
          'classId': doc.id,
          'className': classModel.name,
          'semester': classModel.semester,
          'teacherId': uid,
          'teacherName': user.name,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );
      await batch.commit();
      return classModel;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ------------------------------------------------ join class
  static Future<JoinCodeModel?> findClassByCode(String code) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('join_codes')
          .doc(code.trim().toUpperCase())
          .get();
      if (!doc.exists) return null;
      return JoinCodeModel.fromMap(doc.id, doc.data()!);
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<void> joinClass(JoinCodeModel preview) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    final user = await getCurrentUser();
    if (user == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    final doc = FirebaseFirestore.instance
        .collection('enrollments')
        .doc('${preview.classId}_$uid');
    try {
      final existing = await doc.get();
      if (existing.exists) {
        throw AuthException(StringsManager.errorAlreadyEnrolled);
      }
      await doc.set({
        'classId': preview.classId,
        'studentUid': uid,
        'studentName': user.name,
        'studentId': user.id,
        'joinedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ----------------------------------------------- class details
  static Future<ClassModel?> getClass(String classId) async {
    try {
      final doc = await getClassesCollection().doc(classId).get();
      if (!doc.exists) return null;
      return doc.data();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<List<EnrollmentModel>> getClassEnrollments(
      String classId,
      ) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('enrollments')
          .where('classId', isEqualTo: classId)
          .get();
      final students = snapshot.docs
          .map((doc) => EnrollmentModel.fromMap(doc.id, doc.data()))
          .toList();
      students.sort((a, b) => a.studentName.compareTo(b.studentName));
      return students;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<int> getClassSessionsCount(String classId) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 0;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_sessions')
          .where('classId', isEqualTo: classId)
          .where('teacherId', isEqualTo: uid)
          .get();
      return snapshot.size;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ---------------------------------------- attendance sessions
  static Future<AttendanceSessionModel> createAttendanceSession({
    required String classId,
    required String className,
    required String mode,
    required int radiusMeters,
    required double latitude,
    required double longitude,
    required double accuracy,
    required bool detectMock,
  }) async {
    try {
      final uid = auth.FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw AuthException(StringsManager.errorGeneric);
      }
      final user = await getCurrentUser();
      if (user == null) {
        throw AuthException(StringsManager.errorGeneric);
      }

      QuizModel? quiz;
      if (mode == AttendanceMode.quiz.value) {
        quiz = await getClassQuiz(classId);
        if (quiz == null || !quiz.isComplete) {
          throw AuthException(StringsManager.errorQuizMissing);
        }
      }

      const durationSeconds = 120;
      final now = DateTime.now();
      final expiresAt = now.add(const Duration(seconds: durationSeconds));
      final sessionNumber = await _nextSessionNumber(classId, uid, now);
      final doc =
      FirebaseFirestore.instance.collection('attendance_sessions').doc();

      final batch = FirebaseFirestore.instance.batch();

      batch.set(doc, {
        'classId': classId,
        'className': className,
        'teacherId': uid,
        'sessionNumber': sessionNumber,
        'mode': mode,
        'radiusMeters': radiusMeters,
        'durationSeconds': durationSeconds,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'detectMock': detectMock,
        'status': 'active',
        'startedAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(expiresAt),
      });

      if (quiz != null) {
        for (var i = 0; i < quiz.questions.length; i++) {
          final question = quiz.questions[i];
          batch.set(
            FirebaseFirestore.instance
                .collection('quiz_questions')
                .doc('${doc.id}_${i + 1}'),
            {
              'sessionId': doc.id,
              'classId': classId,
              'teacherId': uid,
              'index': i + 1,
              'text': question.text.trim(),
              'options':
              question.options.map((option) => option.trim()).toList(),
              'correctIndex': question.correctIndex,
            },
          );
        }
        batch.set(
          FirebaseFirestore.instance
              .collection('session_quizzes')
              .doc(doc.id),
          {
            'sessionId': doc.id,
            'classId': classId,
            'questions': [
              for (var i = 0; i < quiz.questions.length; i++)
                {
                  'index': i + 1,
                  'text': quiz.questions[i].text.trim(),
                  'options': quiz.questions[i].options
                      .map((option) => option.trim())
                      .toList(),
                },
            ],
          },
        );
      }

      batch.set(
        FirebaseFirestore.instance
            .collection('class_session_status')
            .doc(classId),
        {
          'sessionId': doc.id,
          'classId': classId,
          'className': className,
          'sessionNumber': sessionNumber,
          'mode': mode,
          'status': 'active',
          'teacherId': uid,
          'teacherName': user.name,
          'latitude': latitude,
          'longitude': longitude,
          'radiusMeters': radiusMeters,
          'detectMock': detectMock,
          'startedAt': Timestamp.fromDate(now),
          'expiresAt': Timestamp.fromDate(expiresAt),
        },
      );

      await batch.commit();

      return AttendanceSessionModel(
        id: doc.id,
        classId: classId,
        className: className,
        teacherId: uid,
        sessionNumber: sessionNumber,
        mode: mode,
        radiusMeters: radiusMeters,
        durationSeconds: durationSeconds,
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
        detectMock: detectMock,
        status: 'active',
        startedAt: now,
        expiresAt: expiresAt,
      );
    } on AuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<String> _nextSessionNumber(
      String classId,
      String teacherId,
      DateTime now,
      ) async {
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    var count = 0;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_sessions')
          .where('classId', isEqualTo: classId)
          .where('teacherId', isEqualTo: teacherId)
          .get();
      count = snapshot.size;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
    final next = (count + 1).toString().padLeft(3, '0');
    return 'ATT-${now.year}-$month$day-$next';
  }
  // ------------------------------------------------- attendance records
  static Stream<List<AttendanceRecordModel>> attendanceRecordsStream({
    required String sessionId,
    required String teacherId,
  }) {
    return FirebaseFirestore.instance
        .collection('attendance_records')
        .where('sessionId', isEqualTo: sessionId)
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snapshot) {
      final records = snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.id, doc.data()))
          .toList();
      records.sort((left, right) {
        final a = left.checkedInAt;
        final b = right.checkedInAt;
        if (a == null || b == null) return 0;
        return a.compareTo(b);
      });
      return records;
    });
  }
  // ------------------------------------------------- class quiz
  static Future<QuizModel?> getClassQuiz(String classId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('quizzes')
          .doc(classId)
          .get();
      if (!doc.exists) return null;
      return QuizModel.fromMap(classId, doc.data() ?? const {});
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  static Future<void> saveClassQuiz({
    required String classId,
    required List<QuizQuestionModel> questions,
  }) async {
    try {
      final uid = auth.FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw AuthException(StringsManager.errorGeneric);
      }
      await FirebaseFirestore.instance.collection('quizzes').doc(classId).set({
        'classId': classId,
        'teacherId': uid,
        'questions': questions.map((question) => question.toMap()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on AuthException {
      rethrow;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // ------------------------------------------- session results
  static Future<List<AttendanceRecordModel>> getSessionRecords({
    required String sessionId,
    required String teacherId,
  }) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_records')
          .where('sessionId', isEqualTo: sessionId)
          .where('teacherId', isEqualTo: teacherId)
          .get();
      final records = snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.id, doc.data()))
          .toList();
      records.sort((left, right) {
        final a = left.checkedInAt;
        final b = right.checkedInAt;
        if (a == null || b == null) return 0;
        return a.compareTo(b);
      });
      return records;
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ------------------------------------------- class history
  static Future<List<AttendanceSessionModel>> getClassSessions(
      String classId,
      ) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_sessions')
          .where('classId', isEqualTo: classId)
          .where('teacherId', isEqualTo: uid)
          .get();
      return snapshot.docs
          .map((doc) => AttendanceSessionModel.fromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<List<AttendanceRecordModel>> getClassRecords(
      String classId,
      ) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_records')
          .where('classId', isEqualTo: classId)
          .where('teacherId', isEqualTo: uid)
          .get();
      return snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // --------------------------------------------------- student home
  static Future<List<EnrollmentModel>> getMyEnrollments() async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('enrollments')
          .where('studentUid', isEqualTo: uid)
          .get();
      return snapshot.docs
          .map((doc) => EnrollmentModel.fromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<SessionStatusModel?> getOpenSessionStatus(
      String classId,
      ) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('class_session_status')
          .doc(classId)
          .get();
      if (!doc.exists) return null;
      return SessionStatusModel.fromMap(classId, doc.data()!);
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // ---------------------------------------------- punch in
  static Future<void> savePunchIn({
    required SessionStatusModel session,
    required Position position,
    required double distanceMeters,
    required bool accepted,
    required bool mockLocation,
    Map<String, int>? answers,
  }) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    final user = await getCurrentUser();
    if (user == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      await FirebaseFirestore.instance
          .collection('attendance_records')
          .doc('${session.sessionId}_$uid')
          .set({
        'sessionId': session.sessionId,
        'classId': session.classId,
        'teacherId': session.teacherId,
        'studentUid': uid,
        'studentName': user.name,
        'studentId': user.id,
        'status': accepted ? 'present' : 'rejected',
        'distanceMeters': distanceMeters,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'checkedInAt': FieldValue.serverTimestamp(),
        'mockLocation': mockLocation,
        if (answers != null) 'answers': answers,
      });
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // ------------------------------------------ quiz (student)
  static Future<SessionQuizModel?> getSessionQuiz(String sessionId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('session_quizzes')
          .doc(sessionId)
          .get();
      if (!doc.exists) return null;
      return SessionQuizModel.fromMap(sessionId, doc.data() ?? const {});
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // -------------------------------------------- quiz scoring
  static Future<void> scoreQuizAnswers({
    required String sessionId,
    required List<AttendanceRecordModel> records,
  }) async {
    final pending = records
        .where((record) => record.quizScore == null && record.answers != null)
        .toList();
    if (pending.isEmpty) return;
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('quiz_questions')
          .where('sessionId', isEqualTo: sessionId)
          .where('teacherId', isEqualTo: uid)
          .get();
      if (snapshot.docs.isEmpty) return;
      final keys = <int, int>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        keys[(data['index'] as num).toInt()] =
            (data['correctIndex'] as num).toInt();
      }
      final batch = FirebaseFirestore.instance.batch();
      for (final record in pending) {
        final answers = record.answers ?? const <String, int>{};
        final result = calculateQuizScore(keys: keys, answers: answers);
        batch.update(
          FirebaseFirestore.instance
              .collection('attendance_records')
              .doc(record.id),
          {'quizScore': result.score, 'quizTotal': result.total},
        );
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  static Future<AttendanceRecordModel?> getMyRecord(String sessionId) async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('attendance_records')
          .doc('${sessionId}_$uid')
          .get();
      if (!doc.exists) return null;
      return AttendanceRecordModel.fromMap(doc.id, doc.data()!);
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }
  // -------------------------------------------- student attendance
  static Future<List<AttendanceRecordModel>> getMyRecords() async {
    final uid = auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw AuthException(StringsManager.errorGeneric);
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('attendance_records')
          .where('studentUid', isEqualTo: uid)
          .get();
      return snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw AuthException(_firebaseMessage(e));
    }
  }

  // -------------------------------------------------- errors
  static String messageFor(Object error) {
    if (error is auth.FirebaseAuthException) return _authMessage(error);
    if (error is FirebaseException) return _firebaseMessage(error);
    if (error is AuthException) return error.message;
    return StringsManager.errorGeneric;
  }

  static String _firebaseMessage(FirebaseException e) {
    assert(() {
      debugPrint('Firestore ${e.code}: ${e.message}');
      return true;
    }());
    switch (e.code) {
      case 'unavailable':
      case 'deadline-exceeded':
      case 'network-request-failed':
        return StringsManager.errorNetwork;
      default:
        return StringsManager.errorGeneric;
    }
  }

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