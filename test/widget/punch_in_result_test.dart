
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/punch_in_screen/widget/punch_in_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initTestLocalization();
  });

  testWidgets('punch-in result renders the rejected and the accepted states',
          (tester) async {
        tester.view.physicalSize = const Size(390, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await pumpApp(
          tester,
          const PunchInResult(
            accepted: false,
            distanceMeters: 42,
            allowedMeters: 25,
            reason: 'Outside the allowed area',
          ),
        );

        expect(find.text(StringsManager.outsideArea), findsOneWidget);
        expect(find.textContaining('42'), findsWidgets);
        expect(find.textContaining('25'), findsWidgets);

        await pumpApp(
          tester,
          const PunchInResult(accepted: true, distanceMeters: 8, allowedMeters: 25),
        );
        await tester.pumpAndSettle();

        expect(find.text(StringsManager.markedPresent), findsOneWidget);
        expect(find.text(StringsManager.outsideArea), findsNothing);
      });
}