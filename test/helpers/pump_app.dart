import 'package:class_track/core/resources/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _fontsLoaded = false;

/// Initializes Flutter test bindings, app fonts, and EasyLocalization without Firebase.
Future<void> initTestLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  if (!_fontsLoaded) {
    final loader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter_18pt-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter_18pt-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter_18pt-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter_18pt-Bold.ttf'));
    await loader.load();
    _fontsLoaded = true;
  }
}

/// Pumps [child] wrapped in EasyLocalization, ScreenUtilInit, and MaterialApp.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  bool wrapInScaffold = true,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: ScreenUtilInit(
        designSize: const Size(390, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, _) {
          return MaterialApp(
            theme: AppTheme.theme,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: wrapInScaffold ? Scaffold(body: child) : child,
          );
        },
      ),
    ),
  );
  // Allow EasyLocalization's FutureBuilder to finish loading asset JSON.
  await tester.pump();
  await tester.pump();
}
