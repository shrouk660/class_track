import 'package:class_track/model/quiz_model.dart';

sealed class QuizBuilderState {}

class QuizBuilderLoading extends QuizBuilderState {}

class QuizBuilderEditing extends QuizBuilderState {
  final List<QuizQuestionModel> questions;
  final int currentIndex;
  final bool isSaving;
  final bool isScanning;
  final int scanVersion;
  final String? errorMessage;

   QuizBuilderEditing({
    required this.questions,
    this.currentIndex = 0,
    this.isSaving = false,
    this.isScanning = false,
    this.scanVersion = 0,
    this.errorMessage,
  });

  QuizQuestionModel get current => questions[currentIndex];

  int get completedCount =>
      questions.where((question) => question.isComplete).length;

  bool get isComplete =>
      questions.isNotEmpty && completedCount == questions.length;

  bool get isFirst => currentIndex == 0;

  bool get isLast => currentIndex == questions.length - 1;

  QuizBuilderEditing copyWith({
    List<QuizQuestionModel>? questions,
    int? currentIndex,
    bool? isSaving,
    bool? isScanning,
    int? scanVersion,
    String? errorMessage,
    bool clearError = false,
  }) {
    return QuizBuilderEditing(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      isSaving: isSaving ?? this.isSaving,
      isScanning: isScanning ?? this.isScanning,
      scanVersion: scanVersion ?? this.scanVersion,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class QuizBuilderSaved extends QuizBuilderState {}

class QuizBuilderError extends QuizBuilderState {
  final String message;

  QuizBuilderError(this.message);
}