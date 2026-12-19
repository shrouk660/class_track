import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_quiz_model.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/student_quiz/view_model/student_quiz_state.dart';
import 'package:class_track/ui/student_quiz/widget/student_quiz_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initTestLocalization();
  });

  testWidgets(
    'StudentQuizContent marks selected option and keeps Submit disabled until all 5 questions are answered',
    (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      final session = SessionStatusModel(
        sessionId: 'session-1',
        classId: 'class-1',
        className: 'Algorithms',
        sessionNumber: 'ATT-2026-0510-001',
        mode: 'quiz',
        status: 'active',
        teacherId: 'teacher-1',
        teacherName: 'Dr. Sara',
        latitude: 30.0,
        longitude: 31.0,
        radiusMeters: 50,
        detectMock: true,
        startedAt: now,
        expiresAt: now.add(const Duration(minutes: 2)),
      );

      final quiz = SessionQuizModel(
        sessionId: 'session-1',
        questions: [
          for (var i = 1; i <= 5; i++)
            QuizPublicQuestion(
              index: i,
              text: 'Question $i',
              options: [
                'Q$i Option A',
                'Q$i Option B',
                'Q$i Option C',
                'Q$i Option D',
              ],
            ),
        ],
      );

      var quizState = StudentQuizReady(quiz: quiz, session: session);
      var submitCount = 0;

      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return StudentQuizContent(
              state: quizState,
              onSelectAnswer: (question, option) {
                setState(() {
                  final next = Map<int, int>.from(quizState.answers);
                  next[question] = option;
                  quizState = quizState.copyWith(answers: next);
                });
              },
              onGoTo: (index) {
                setState(() {
                  quizState = quizState.copyWith(currentIndex: index);
                });
              },
              onSubmit: () => submitCount++,
            );
          },
        ),
      );

      // Select option B on Q1 and verify it renders as checked.
      await tester.tap(find.text('Q1 Option B'));
      await tester.pump();
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_off), findsNWidgets(3));
      expect(quizState.answers[1], 1);

      // Jump to Q5 with only Q1 answered: Submit must be disabled.
      await tester.tap(find.text('Q5'));
      await tester.pump();
      expect(find.text(StringsManager.submitQuiz), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      // Answer Q2, Q3, Q4, and Q5; Submit remains disabled until Q5 is answered.
      for (var q = 2; q <= 4; q++) {
        await tester.tap(find.text('Q$q'));
        await tester.pump();
        await tester.tap(find.text('Q$q Option A'));
        await tester.pump();
      }

      await tester.tap(find.text('Q5'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      await tester.tap(find.text('Q5 Option A'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(submitCount, 1);
    },
  );
}
