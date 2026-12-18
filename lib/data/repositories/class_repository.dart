import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/model/join_code_model.dart';

/// Contract for class management and enrollment operations.
abstract interface class ClassRepository {
  Future<List<ClassModel>> getTeacherClasses(String teacherId);

  Future<ClassModel> createClass({
    required String name,
    required String semester,
    required String joinCode,
  });

  Future<JoinCodeModel?> findClassByCode(String code);

  Future<void> joinClass(JoinCodeModel preview);

  Future<ClassModel?> getClass(String classId);

  Future<List<EnrollmentModel>> getClassEnrollments(String classId);

  Future<List<EnrollmentModel>> getMyEnrollments();
}
