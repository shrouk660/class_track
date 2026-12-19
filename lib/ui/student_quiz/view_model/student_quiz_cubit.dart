import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/remote/services/location_service.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/quiz_repository.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/student_quiz/view_model/student_quiz_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/utils/attendance_rules.dart';

class StudentQuizCubit extends Cubit<StudentQuizState> {
  StudentQuizCubit(
    this.session,
    this._quizRepository,
    this._attendanceRepository,
  ) : super(StudentQuizLoading());

  final SessionStatusModel session;
  final QuizRepository _quizRepository;
  final AttendanceRepository _attendanceRepository;

  Future<void> load() async {
    try {
      final quiz = await _quizRepository.getSessionQuiz(session.sessionId);
      if (isClosed) return;
      if (quiz == null || quiz.questions.isEmpty) {
        emit(StudentQuizError(StringsManager.errorQuizMissing));
        return;
      }
      emit(StudentQuizReady(quiz: quiz, session: session));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(StudentQuizError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(StudentQuizError(StringsManager.errorGeneric));
    }
  }

  void selectAnswer(int questionIndex, int optionIndex) {
    final current = state;
    if (current is! StudentQuizReady || current.isSubmitting) return;
    final answers = Map<int, int>.from(current.answers);
    answers[questionIndex] = optionIndex;
    emit(current.copyWith(answers: answers, clearError: true));
  }

  void goTo(int index) {
    final current = state;
    if (current is! StudentQuizReady) return;
    if (index < 0 || index >= current.quiz.questions.length) return;
    emit(current.copyWith(currentIndex: index));
  }

  Future<void> submit() async {
    final current = state;
    if (current is! StudentQuizReady || current.isSubmitting) return;
    if (!current.isAnswered) {
      emit(current.copyWith(errorMessage: StringsManager.errorAnswerAll));
      return;
    }
    if (!session.isOpenAt(DateTime.now())) {
      emit(StudentQuizError(StringsManager.sessionExpired));
      return;
    }
    emit(current.copyWith(isSubmitting: true, clearError: true));
    try {
      final position = await LocationService.currentPosition();
      if (isClosed) return;
      final distance = Geolocator.distanceBetween(
        session.latitude,
        session.longitude,
        position.latitude,
        position.longitude,
      );

      final verdict = AttendanceRules.decide(
        distanceMeters: distance,
        accuracy: position.accuracy,
        radiusMeters: session.radiusMeters,
        mockDetected: position.isMocked,
        detectMock: session.detectMock,
      );

      // Weak signal: write nothing, same as Punch In.
      if (verdict == PunchInVerdict.weakSignal) {
        final latest = state;
        if (latest is! StudentQuizReady) return;
        emit(latest.copyWith(
          isSubmitting: false,
          errorMessage: StringsManager.reasonLowAccuracy(
            position.accuracy.round(),
          ),
        ));
        return;
      }

      await _attendanceRepository.savePunchIn(
        session: session,
        position: position,
        distanceMeters: distance,
        accepted: verdict == PunchInVerdict.accepted,
        mockLocation: position.isMocked,
        answers: {
          for (final entry in current.answers.entries)
            entry.key.toString(): entry.value,
        },
      );
      if (isClosed) return;
      final record = await _attendanceRepository.getMyRecord(session.sessionId);
      if (isClosed) return;
      emit(StudentQuizSubmitted(record?.quizScore, record?.quizTotal));
    } on AuthException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is! StudentQuizReady) return;
      emit(latest.copyWith(isSubmitting: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is! StudentQuizReady) return;
      emit(latest.copyWith(
        isSubmitting: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }
}