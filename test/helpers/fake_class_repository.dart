import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/model/join_code_model.dart';

/// Configurable fake implementation of [ClassRepository] for unit tests.
class FakeClassRepository implements ClassRepository {
  Future<ClassModel> Function({
    required String name,
    required String semester,
    required String joinCode,
  })? onCreateClass;

  Future<JoinCodeModel?> Function(String code)? onFindClassByCode;
  Future<void> Function(JoinCodeModel preview)? onJoinClass;

  @override
  Future<ClassModel> createClass({
    required String name,
    required String semester,
    required String joinCode,
  }) async {
    if (onCreateClass != null) {
      return onCreateClass!(
        name: name,
        semester: semester,
        joinCode: joinCode,
      );
    }
    return ClassModel(
      id: 'class-1',
      name: name,
      semester: semester,
      joinCode: joinCode,
      teacherId: 'teacher-1',
    );
  }

  @override
  Future<JoinCodeModel?> findClassByCode(String code) async {
    if (onFindClassByCode != null) {
      return onFindClassByCode!(code);
    }
    return null;
  }

  @override
  Future<void> joinClass(JoinCodeModel preview) async {
    if (onJoinClass != null) {
      await onJoinClass!(preview);
    }
  }

  @override
  Future<ClassModel?> getClass(String classId) async => null;

  @override
  Future<List<EnrollmentModel>> getClassEnrollments(String classId) async => [];

  @override
  Future<List<EnrollmentModel>> getMyEnrollments() async => [];

  @override
  Future<List<ClassModel>> getTeacherClasses(String teacherId) async => [];
}
