import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/join_code_model.dart';
import 'package:class_track/ui/join_class/view_model/join_class_cubit.dart';
import 'package:class_track/ui/join_class/view_model/join_class_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_class_repository.dart';

void main() {
  test(
    'JoinClassCubit emits errorInvalidClassCode for unknown code and already-enrolled error on duplicate join',
    () async {
      final repo = FakeClassRepository()
        ..onFindClassByCode = (_) async => null;
      final cubit = JoinClassCubit(repo);

      cubit.onCodeChanged('AB23CD');
      await cubit.lookUp();

      final unknownState = cubit.state as JoinClassEditing;
      expect(unknownState.isLookingUp, isFalse);
      expect(unknownState.errorMessage, StringsManager.errorInvalidClassCode);

      const preview = JoinCodeModel(
        code: 'AB23CD',
        classId: 'class-1',
        className: 'Algorithms',
        semester: 'Fall 2026',
        teacherId: 'teacher-1',
        teacherName: 'Dr. Sara',
      );
      repo.onFindClassByCode = (_) async => preview;
      repo.onJoinClass = (_) async {
        throw AuthException(StringsManager.errorAlreadyEnrolled);
      };

      cubit.onCodeChanged('AB23CD');
      await cubit.lookUp();
      await cubit.join();

      final enrolledState = cubit.state as JoinClassEditing;
      expect(enrolledState.isJoining, isFalse);
      expect(enrolledState.errorMessage, StringsManager.errorAlreadyEnrolled);

      await cubit.close();
    },
  );
}
