import 'package:class_track/core/utils/quiz_scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const keys = <int, int>{1: 0, 2: 1, 3: 2, 4: 3, 5: 0};

  test('three right answers out of five give 3/5', () {
    final result = calculateQuizScore(
      keys: keys,
      answers: const {'1': 0, '2': 1, '3': 2, '4': 0, '5': 1},
    );
    expect(result.score, 3);
    expect(result.total, 5);
  });

  test('all right answers give 5/5', () {
    final result = calculateQuizScore(
      keys: keys,
      answers: const {'1': 0, '2': 1, '3': 2, '4': 3, '5': 0},
    );
    expect(result.score, 5);
    expect(result.total, 5);
  });

  test('no answers give 0/5', () {
    final result = calculateQuizScore(keys: keys, answers: const {});
    expect(result.score, 0);
    expect(result.total, 5);
  });

  test('a question number that is not a number is skipped, not counted', () {
    final result = calculateQuizScore(
      keys: keys,
      answers: const {'one': 0, '1': 0},
    );
    expect(result.score, 1);
  });
}
