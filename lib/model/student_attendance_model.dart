/// سطر واحد في My attendance: سجل الطالب في سيشن واحدة.
class StudentAttendanceModel {
  final String sessionId;
  final String classId;
  final String className;
  final String status;
  final double distanceMeters;
  final DateTime? checkedInAt;
  final int? quizScore;
  final int? quizTotal;

  const StudentAttendanceModel({
    required this.sessionId,
    required this.classId,
    required this.className,
    required this.status,
    required this.distanceMeters,
    this.checkedInAt,
    this.quizScore,
    this.quizTotal,
  });

  bool get isPresent => status == 'present';

  bool get isRejected => status == 'rejected';

  bool get hasScore => quizScore != null && quizTotal != null;

  StudentAttendanceModel withClassName(String name) {
    return StudentAttendanceModel(
      sessionId: sessionId,
      classId: classId,
      className: name,
      status: status,
      distanceMeters: distanceMeters,
      checkedInAt: checkedInAt,
      quizScore: quizScore,
      quizTotal: quizTotal,
    );
  }

  String get dateLabel {
    final at = checkedInAt;
    if (at == null) return '--/--';
    final day = at.day.toString().padLeft(2, '0');
    final month = at.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  String get timeLabel {
    final at = checkedInAt;
    if (at == null) return '--:--';
    final hour = at.hour.toString().padLeft(2, '0');
    final minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}