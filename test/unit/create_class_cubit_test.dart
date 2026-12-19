import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/ui/create_class/view_model/creat_class_state.dart';
import 'package:class_track/ui/create_class/view_model/create_class_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_class_repository.dart';

void main() {
  test(
    'CreateClassCubit emits isSubmitting true then CreateClassCreated on success, and error message on AuthException',
    () async {
      final repo = FakeClassRepository();
      final cubit = CreateClassCubit(repo);
      final emitted = <CreateClassState>[];
      final sub = cubit.stream.listen(emitted.add);

      await cubit.create(name: 'Algorithms', semester: 'Fall 2026');
      await Future<void>.delayed(Duration.zero);

      expect(emitted.length, 2);
      expect(emitted[0], isA<CreateClassEditing>());
      expect((emitted[0] as CreateClassEditing).isSubmitting, isTrue);
      expect(emitted[1], isA<CreateClassCreated>());
      expect((emitted[1] as CreateClassCreated).classModel.name, 'Algorithms');

      await sub.cancel();
      await cubit.close();

      final failingRepo = FakeClassRepository()
        ..onCreateClass = ({
          required String name,
          required String semester,
          required String joinCode,
        }) async {
          throw const AuthException('Create class failed');
        };
      final failingCubit = CreateClassCubit(failingRepo);
      final failureStates = <CreateClassState>[];
      final failSub = failingCubit.stream.listen(failureStates.add);

      await failingCubit.create(name: 'Algorithms', semester: 'Fall 2026');
      await Future<void>.delayed(Duration.zero);

      expect(failureStates.length, 2);
      expect((failureStates[0] as CreateClassEditing).isSubmitting, isTrue);
      final errorState = failureStates[1] as CreateClassEditing;
      expect(errorState.isSubmitting, isFalse);
      expect(errorState.errorMessage, 'Create class failed');

      await failSub.cancel();
      await failingCubit.close();
    },
  );
}
