/// حكم الحضور في مكان واحد، بعيد عن الـ cubit، عشان يتختبر من غير جهاز.
enum PunchInVerdict { accepted, outsideArea, weakSignal, mockLocation }

abstract final class AttendanceRules {
  static bool isWithinRadius({
    required double distanceMeters,
    required int radiusMeters,
  }) {
    return distanceMeters <= radiusMeters;
  }

  static bool hasUsableAccuracy({
    required double accuracy,
    required int radiusMeters,
  }) {
    return accuracy <= radiusMeters;
  }

  static PunchInVerdict decide({
    required double distanceMeters,
    required double accuracy,
    required int radiusMeters,
    required bool mockDetected,
    required bool detectMock,
  }) {
    if (detectMock && mockDetected) return PunchInVerdict.mockLocation;
    if (!hasUsableAccuracy(accuracy: accuracy, radiusMeters: radiusMeters)) {
      return PunchInVerdict.weakSignal;
    }
    if (!isWithinRadius(
      distanceMeters: distanceMeters,
      radiusMeters: radiusMeters,
    )) {
      return PunchInVerdict.outsideArea;
    }
    return PunchInVerdict.accepted;
  }
}