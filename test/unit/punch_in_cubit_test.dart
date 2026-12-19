import 'package:class_track/ui/punch_in_screen/view_model/punch_in_cubit.dart';
import 'package:class_track/ui/punch_in_screen/view_model/punch_in_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import '../helpers/fake_attendance_repository.dart';

/// Builds the cubit with a fixed position and permissions.
PunchInCubit buildCubit({
  required FakeAttendanceRepository attendance,
  Position? position,
  LocationPermission permission = LocationPermission.whileInUse,
}) {
  return PunchInCubit(
    fakeSession(),
    attendance,
    locate: () async => position ?? fakePosition(),
    checkPermission: () async => permission,
    requestPermission: () async => permission,
    openSettings: () async {},
  );
}

void main() {

  test('accepted: inside the radius with a good fix writes one present record',
          () async {
        final attendance = FakeAttendanceRepository();
        final cubit = buildCubit(
          attendance: attendance,
          position: fakePosition(accuracy: 5),
        );

        await cubit.punchIn();

        expect(cubit.state, isA<PunchInAccepted>());
        expect(attendance.savePunchInCalls, 1);
        expect(attendance.lastAccepted, isTrue);
        expect(attendance.lastDistanceMeters, lessThanOrEqualTo(25));
      });

  test('outside area: 111 m away is rejected and saved as rejected', () async {
    final attendance = FakeAttendanceRepository();
    final cubit = buildCubit(
      attendance: attendance,
      position: fakePosition(latitude: 30.0454, accuracy: 5),
    );

    await cubit.punchIn();

    expect(cubit.state, isA<PunchInRejected>());
    expect(attendance.savePunchInCalls, 1);
    expect(attendance.lastAccepted, isFalse);
    expect(attendance.lastDistanceMeters, greaterThan(25));
  });

  test('weak signal: no record is written at all', () async {
    final attendance = FakeAttendanceRepository();
    final cubit = buildCubit(
      attendance: attendance,
      position: fakePosition(accuracy: 30),
    );

    await cubit.punchIn();

    expect(cubit.state, isA<PunchInWeakSignal>());
    expect(attendance.savePunchInCalls, 0);
  });

  test('already recorded: the student is told, and nothing is overwritten',
          () async {
        final attendance = FakeAttendanceRepository(myRecord: fakeRecord());
        final cubit = buildCubit(attendance: attendance);

        await cubit.punchIn();

        expect(cubit.state, isA<PunchInAlreadyRecorded>());
        expect(attendance.savePunchInCalls, 0);
      });

  test('mock location: rejected with the mock flag, and saved as rejected',
          () async {
        final attendance = FakeAttendanceRepository();
        final cubit = buildCubit(
          attendance: attendance,
          position: fakePosition(accuracy: 5, isMocked: true),
        );

        await cubit.punchIn();


        expect(cubit.state, isA<PunchInRejected>());
        final state = cubit.state as PunchInRejected;
        expect(state.mockDetected, isTrue);
        expect(attendance.savePunchInCalls, 1);
        expect(attendance.lastAccepted, isFalse);
        expect(attendance.lastMockLocation, isTrue);
      });
}
