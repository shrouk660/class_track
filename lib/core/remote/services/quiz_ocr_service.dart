import 'package:class_track/model/quiz_model.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

abstract final class QuizOcrService {
  static final RegExp _questionLine = RegExp(
    r'^q\s*\d+\s*[.)\]]\s*(.*)$',
    caseSensitive: false,
  );
  static final RegExp _optionLine = RegExp(
    r'^[a-d]\s*[.)\]]\s*(.*)$',
    caseSensitive: false,
  );
  static Future<List<QuizQuestionModel>> readSheet(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final result = await recognizer.processImage(inputImage);
      return parseSheet(result.text);
    } finally {
      await recognizer.close();
    }
  }
  static List<QuizQuestionModel> parseSheet(String raw) {
    final questions = <QuizQuestionModel>[];
    String? currentText;
    List<String>? currentOptions;

    void flushCurrent() {
      if (currentText == null || currentOptions == null) return;
      if (questions.length >= QuizModel.questionCount) return;
      final padded = List<String>.from(currentOptions);
      while (padded.length < QuizQuestionModel.optionCount) {
        padded.add('');
      }
      questions.add(
        QuizQuestionModel(
          text: currentText.trim(),
          options: padded.take(QuizQuestionModel.optionCount).toList(),
          correctIndex: -1,
        ),
      );
    }
    for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      final qMatch = _questionLine.firstMatch(line);
      if (qMatch != null) {
        flushCurrent();
        if (questions.length >= QuizModel.questionCount) {
          currentText = null;
          currentOptions = null;
          break;
        }
        currentText = (qMatch.group(1) ?? '').trim();
        currentOptions = <String>[];
        continue;
      }
      if (currentText == null || currentOptions == null) continue;
      final oMatch = _optionLine.firstMatch(line);
      if (oMatch != null) {
        if (currentOptions.length < QuizQuestionModel.optionCount) {
          currentOptions.add((oMatch.group(1) ?? '').trim());
        }
        continue;
      }
      if (currentOptions.isEmpty) {
        currentText = currentText.isEmpty ? line : '$currentText $line';
      }
    }
    flushCurrent();
    return questions;
  }
}
