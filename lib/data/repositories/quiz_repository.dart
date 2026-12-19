import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/quiz_model.dart';
import 'package:class_track/model/session_quiz_model.dart';

/// Contract for class and session quiz operations.
abstract interface class QuizRepository {
  Future<QuizModel?> getClassQuiz(String classId);

  Future<void> saveClassQuiz({
    required String classId,
    required List<QuizQuestionModel> questions,
  });

  Future<SessionQuizModel?> getSessionQuiz(String sessionId);

  Future<void> scoreQuizAnswers({
    required String sessionId,
    required List<AttendanceRecordModel> records,
  });
}
