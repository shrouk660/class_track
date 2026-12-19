import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/quiz_builder/widget/quiz_option_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initTestLocalization();
  });

  testWidgets(
    'QuizOptionRow calls onSelectCorrect when circle is tapped and shows Correct only when isCorrect is true',
    (tester) async {
      var selectCorrectCount = 0;

      await pumpApp(
        tester,
        QuizOptionRow(
          label: 'Option 1',
          value: 'Answer A',
          isCorrect: false,
          enabled: true,
          onChanged: (_) {},
          onSelectCorrect: () => selectCorrectCount++,
        ),
      );

      expect(find.text(StringsManager.correct), findsNothing);

      final circleTapTarget = find
          .descendant(
            of: find.byType(QuizOptionRow),
            matching: find.byType(GestureDetector),
          )
          .first;
      await tester.tap(circleTapTarget);
      await tester.pump();

      expect(selectCorrectCount, 1);

      await pumpApp(
        tester,
        QuizOptionRow(
          label: 'Option 1',
          value: 'Answer A',
          isCorrect: true,
          enabled: true,
          onChanged: (_) {},
          onSelectCorrect: () => selectCorrectCount++,
        ),
      );

      expect(find.text('Correct'), findsOneWidget);
      expect(find.text(StringsManager.correct), findsOneWidget);
    },
  );
}
