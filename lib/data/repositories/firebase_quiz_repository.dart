import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/data/repositories/quiz_repository.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/quiz_model.dart';
import 'package:class_track/model/session_quiz_model.dart';

/// Firebase-backed implementation of [QuizRepository].
class FirebaseQuizRepository implements QuizRepository {
  @override
  Future<QuizModel?> getClassQuiz(String classId) {
    return FirebaseManager.getClassQuiz(classId);
  }

  @override
  Future<void> saveClassQuiz({
    required String classId,
    required List<QuizQuestionModel> questions,
  }) {
    return FirebaseManager.saveClassQuiz(
      classId: classId,
      questions: questions,
    );
  }

  @override
  Future<SessionQuizModel?> getSessionQuiz(String sessionId) {
    return FirebaseManager.getSessionQuiz(sessionId);
  }

  @override
  Future<void> scoreQuizAnswers({
    required String sessionId,
    required List<AttendanceRecordModel> records,
  }) {
    return FirebaseManager.scoreQuizAnswers(
      sessionId: sessionId,
      records: records,
    );
  }
}
