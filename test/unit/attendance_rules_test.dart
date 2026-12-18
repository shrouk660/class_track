import 'package:class_track/core/utils/attendance_rules.dart';
import 'package:flutter_test/flutter_test.dart';

PunchInVerdict _decide({
  double distance = 10,
  double accuracy = 5,
  int radius = 25,
  bool mocked = false,
  bool detectMock = true,
}) =>
    AttendanceRules.decide(
      distanceMeters: distance,
      accuracy: accuracy,
      radiusMeters: radius,
      mockDetected: mocked,
      detectMock: detectMock,
    );

void main() {
  group('isWithinRadius', () {
    test('inside the radius is accepted', () {
      expect(AttendanceRules.isWithinRadius(distanceMeters: 20, radiusMeters: 25), isTrue);
    });
    test('boundary: distance == radius is accepted', () {
      expect(AttendanceRules.isWithinRadius(distanceMeters: 25, radiusMeters: 25), isTrue);
    });
    test('just outside the radius is rejected', () {
      expect(AttendanceRules.isWithinRadius(distanceMeters: 25.01, radiusMeters: 25), isFalse);
    });
  });

  group('decide', () {
    test('close, accurate, real GPS -> accepted', () {
      expect(_decide(), PunchInVerdict.accepted);
    });
    test('far away -> outsideArea', () {
      expect(_decide(distance: 80), PunchInVerdict.outsideArea);
    });
    test('accuracy worse than radius -> weakSignal (not saved)', () {
      expect(_decide(accuracy: 40), PunchInVerdict.weakSignal);
    });
    test('mock location with detectMock on -> mockLocation', () {
      expect(_decide(mocked: true), PunchInVerdict.mockLocation);
    });
    test('mock location ignored when detectMock is off', () {
      expect(_decide(mocked: true, detectMock: false), PunchInVerdict.accepted);
    });
    test('mock has priority over weak signal', () {
      expect(_decide(mocked: true, accuracy: 99), PunchInVerdict.mockLocation);
    });
  });
}