import 'package:class_track/model/session_quiz_model.dart';
import 'package:class_track/model/session_status_model.dart';

sealed class StudentQuizState {}

class StudentQuizLoading extends StudentQuizState {}

class StudentQuizReady extends StudentQuizState {
  final SessionQuizModel quiz;
  final SessionStatusModel session;
  final int currentIndex;
  final Map<int, int> answers;
  final bool isSubmitting;
  final String? errorMessage;

   StudentQuizReady({
    required this.quiz,
    required this.session,
    this.currentIndex = 0,
    this.answers = const {},
    this.isSubmitting = false,
    this.errorMessage,
  });

  bool get isAnswered => answers.length == quiz.questions.length;

  StudentQuizReady copyWith({
    int? currentIndex,
    Map<int, int>? answers,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentQuizReady(
      quiz: quiz,
      session: session,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StudentQuizSubmitted extends StudentQuizState {
  final int? score;
  final int? total;

  StudentQuizSubmitted(this.score, this.total);
}

class StudentQuizError extends StudentQuizState {
  final String message;

  StudentQuizError(this.message);
}