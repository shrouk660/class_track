import 'package:class_track/model/quiz_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'QuizQuestionModel.isComplete requires non-empty text, 4 non-empty options, and correctIndex in 0..3',
    () {
      const valid = QuizQuestionModel(
        text: 'What is 2 + 2?',
        options: ['1', '2', '3', '4'],
        correctIndex: 3,
      );
      expect(valid.isComplete, isTrue);
      expect(valid.copyWith(correctIndex: 0).isComplete, isTrue);

      expect(valid.copyWith(text: '   ').isComplete, isFalse);
      expect(valid.copyWith(options: ['1', '2', '3']).isComplete, isFalse);
      expect(
        valid.copyWith(options: ['1', '2', '3', '4', '5']).isComplete,
        isFalse,
      );
      expect(valid.copyWith(options: ['1', ' ', '3', '4']).isComplete, isFalse);
      expect(valid.copyWith(correctIndex: -1).isComplete, isFalse);
      expect(valid.copyWith(correctIndex: 4).isComplete, isFalse);
    },
  );
}
