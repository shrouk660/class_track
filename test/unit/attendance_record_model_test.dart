import 'package:class_track/model/attendance_record_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AttendanceRecordModel.fromMap converts answers to Map<String, int> and keeps quizScore null when absent',
    () {
      final record = AttendanceRecordModel.fromMap('rec-1', {
        'sessionId': 'session-1',
        'classId': 'class-1',
        'teacherId': 'teacher-1',
        'studentUid': 'uid-1',
        'studentName': 'Student One',
        'studentId': '20230145',
        'status': 'present',
        'distanceMeters': 12.5,
        'answers': {
          '1': 2,
          '2': 0.0,
        },
      });

      expect(record.answers, isA<Map<String, int>>());
      expect(record.answers, {'1': 2, '2': 0});
      expect(record.quizScore, isNull);
    },
  );
}
