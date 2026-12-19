import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/model/join_code_model.dart';

/// Firebase-backed implementation of [ClassRepository].
class FirebaseClassRepository implements ClassRepository {
  @override
  Future<List<ClassModel>> getTeacherClasses(String teacherId) {
    return FirebaseManager.getTeacherClasses(teacherId);
  }

  @override
  Future<ClassModel> createClass({
    required String name,
    required String semester,
    required String joinCode,
  }) {
    return FirebaseManager.createClass(
      name: name,
      semester: semester,
      joinCode: joinCode,
    );
  }

  @override
  Future<JoinCodeModel?> findClassByCode(String code) {
    return FirebaseManager.findClassByCode(code);
  }

  @override
  Future<void> joinClass(JoinCodeModel preview) {
    return FirebaseManager.joinClass(preview);
  }

  @override
  Future<ClassModel?> getClass(String classId) {
    return FirebaseManager.getClass(classId);
  }

  @override
  Future<List<EnrollmentModel>> getClassEnrollments(String classId) {
    return FirebaseManager.getClassEnrollments(classId);
  }

  @override
  Future<List<EnrollmentModel>> getMyEnrollments() {
    return FirebaseManager.getMyEnrollments();
  }
}
