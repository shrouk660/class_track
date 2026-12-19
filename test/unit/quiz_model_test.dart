import 'package:class_track/model/quiz_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'QuizModel.fromMap pads a short question list to 5 and parses updatedAt',
    () {
      final updatedAt = DateTime(2026, 5, 10, 14, 30);
      final quiz = QuizModel.fromMap('class-1', {
        'teacherId': 'teacher-1',
        'updatedAt': Timestamp.fromDate(updatedAt),
        'questions': [
          {
            'text': 'Q1',
            'options': ['A', 'B', 'C', 'D'],
            'correctIndex': 0,
          },
          {
            'text': 'Q2',
            'options': ['E', 'F', 'G', 'H'],
            'correctIndex': 2,
          },
        ],
      });

      expect(quiz.classId, 'class-1');
      expect(quiz.teacherId, 'teacher-1');
      expect(quiz.updatedAt, updatedAt);
      expect(quiz.questions.length, 5);
      expect(quiz.questions[0].text, 'Q1');
      expect(quiz.questions[1].text, 'Q2');
      expect(quiz.questions[2].isComplete, isFalse);
      expect(quiz.questions[3].text, '');
      expect(quiz.questions[4].correctIndex, -1);
    },
  );
}
