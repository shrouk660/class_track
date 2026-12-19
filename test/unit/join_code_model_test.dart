import 'package:class_track/model/join_code_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'JoinCodeModel.fromMap maps all fields and falls back to empty string for missing keys',
    () {
      final full = JoinCodeModel.fromMap('AB23CD', {
        'classId': 'class-1',
        'className': 'Algorithms',
        'semester': 'Fall 2026',
        'teacherId': 'teacher-1',
        'teacherName': 'Dr. Sara',
      });

      expect(full.code, 'AB23CD');
      expect(full.classId, 'class-1');
      expect(full.className, 'Algorithms');
      expect(full.semester, 'Fall 2026');
      expect(full.teacherId, 'teacher-1');
      expect(full.teacherName, 'Dr. Sara');

      final missing = JoinCodeModel.fromMap('XY45ZW', {
        'classId': 'class-2',
      });

      expect(missing.code, 'XY45ZW');
      expect(missing.classId, 'class-2');
      expect(missing.className, '');
      expect(missing.semester, '');
      expect(missing.teacherId, '');
      expect(missing.teacherName, '');
    },
  );
}
