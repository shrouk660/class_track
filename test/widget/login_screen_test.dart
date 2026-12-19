import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/login/screen/login_screen.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

class _SpyAuthCubit extends AuthCubit {
  _SpyAuthCubit(super.authRepository);

  bool loginCalled = false;

  @override
  Future<void> login(String id, String password) async {
    loginCalled = true;
    return super.login(id, password);
  }
}

void main() {
  setUpAll(() async {
    await initTestLocalization();
  });

  testWidgets(
    'LogInScreen shows validation messages and never calls AuthCubit when submitting empty form',
    (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeRepo = FakeAuthRepository();
      final cubit = _SpyAuthCubit(fakeRepo);
      addTearDown(cubit.close);

      await pumpApp(
        tester,
        BlocProvider<AuthCubit>.value(
          value: cubit,
          child: const LogInScreen(),
        ),
        wrapInScaffold: false,
      );

      final loginButton = find.byType(ElevatedButton);
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text(StringsManager.errorRequired), findsNWidgets(2));
      expect(cubit.loginCalled, isFalse);
      expect(fakeRepo.loginCallCount, 0);
    },
  );
}
