import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/remote/services/quiz_ocr_service.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/quiz_repository.dart';
import 'package:class_track/model/quiz_model.dart';
import 'package:class_track/ui/quiz_builder/view_model/quiz_builder_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class QuizBuilderCubit extends Cubit<QuizBuilderState> {
  QuizBuilderCubit(this.classId, this._quizRepository)
      : super(QuizBuilderLoading());

  final String classId;
  final QuizRepository _quizRepository;

  Future<void> load() async {
    emit(QuizBuilderLoading());
    try {
      final quiz = await _quizRepository.getClassQuiz(classId);
      if (isClosed) return;
      emit(QuizBuilderEditing(
        questions: quiz?.questions ?? QuizModel.empty(classId).questions,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(QuizBuilderError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(QuizBuilderError(StringsManager.errorGeneric));
    }
  }

  void selectQuestion(int index) {
    final current = state;
    if (current is! QuizBuilderEditing || current.isSaving || current.isScanning) {
      return;
    }
    if (index < 0 || index >= current.questions.length) return;
    if (index == current.currentIndex) return;
    emit(current.copyWith(currentIndex: index, clearError: true));
  }

  void updateText(String value) {
    final current = state;
    if (current is! QuizBuilderEditing || current.isSaving || current.isScanning) {
      return;
    }
    _replaceCurrent(current.current.copyWith(text: value));
  }

  void updateOption(int index, String value) {
    final current = state;
    if (current is! QuizBuilderEditing || current.isSaving || current.isScanning) {
      return;
    }
    _replaceCurrent(current.current.withOption(index, value));
  }

  void selectCorrect(int index) {
    final current = state;
    if (current is! QuizBuilderEditing || current.isSaving || current.isScanning) {
      return;
    }
    _replaceCurrent(current.current.copyWith(correctIndex: index));
  }

  void previous() {
    final current = state;
    if (current is! QuizBuilderEditing) return;
    selectQuestion(current.currentIndex - 1);
  }

  void next() {
    final current = state;
    if (current is! QuizBuilderEditing) return;
    selectQuestion(current.currentIndex + 1);
  }

  void _replaceCurrent(QuizQuestionModel question) {
    final current = state;
    if (current is! QuizBuilderEditing) return;
    final questions = List<QuizQuestionModel>.from(current.questions);
    questions[current.currentIndex] = question;
    emit(current.copyWith(questions: questions, clearError: true));
  }
  Future<void> scanSheet() async {
    final current = state;
    if (current is! QuizBuilderEditing ||
        current.isScanning ||
        current.isSaving) {
      return;
    }
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
      );
      if (picked == null || isClosed) return;

      final active = state;
      if (active is! QuizBuilderEditing) return;
      emit(active.copyWith(isScanning: true, clearError: true));

      final scanned = await QuizOcrService.readSheet(picked.path);
      if (isClosed) return;
      final latest = state;
      if (latest is! QuizBuilderEditing) return;

      if (scanned.isEmpty) {
        emit(latest.copyWith(
          isScanning: false,
          errorMessage: StringsManager.ocrNoQuestions,
        ));
        return;
      }

      final updated = List<QuizQuestionModel>.from(latest.questions);
      final count =
          scanned.length < updated.length ? scanned.length : updated.length;
      for (var i = 0; i < count; i++) {
        updated[i] = scanned[i];
      }

      emit(latest.copyWith(
        questions: updated,
        currentIndex: 0,
        isScanning: false,
        scanVersion: latest.scanVersion + 1,
        clearError: true,
      ));
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is! QuizBuilderEditing) return;
      emit(latest.copyWith(
        isScanning: false,
        errorMessage: StringsManager.ocrFailed,
      ));
    }
  }

  Future<void> save() async {
    final current = state;
    if (current is! QuizBuilderEditing || current.isSaving || current.isScanning) {
      return;
    }
    if (!current.isComplete) {
      emit(current.copyWith(errorMessage: StringsManager.errorQuizIncomplete));
      return;
    }

    emit(current.copyWith(isSaving: true, clearError: true));
    try {
      await _quizRepository.saveClassQuiz(
        classId: classId,
        questions: current.questions,
      );
      if (isClosed) return;
      emit(QuizBuilderSaved());
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(current.copyWith(isSaving: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(
        isSaving: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }
}