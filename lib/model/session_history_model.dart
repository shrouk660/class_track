import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/enrollment_model.dart';

/// سيشن واحدة في تاب History: السيشن نفسها وأرقامها ونسبتها.
/// النسبة = الحاضر ÷ عدد الطلاب اللي كانوا منضمين للكلاس وقت السيشن،
/// مش عدد طلاب الكلاس النهارده، عشان طالب انضم بعد السيشن ميتحسبش غايب.
class SessionHistoryModel {
  final AttendanceSessionModel session;

  /// عدد الطلاب المنضمين وقت بداية السيشن.
  final int studentsCount;
  final int presentCount;
  final int rejectedCount;

  const SessionHistoryModel({
    required this.session,
    required this.studentsCount,
    required this.presentCount,
    required this.rejectedCount,
  });

  /// أقل من نص الكلاس = سيشن ضعيفة، وبتتلوّن بلون مختلف في الرسم.
  static const int weakBelow = 50;

  int get absentCount {
    final absent = studentsCount - presentCount - rejectedCount;
    return absent < 0 ? 0 : absent;
  }

  int get ratePercent {
    if (studentsCount == 0) return 0;
    return (presentCount / studentsCount * 100).round();
  }

  bool get isWeak => ratePercent < weakBelow;

  /// الرقم اللي على يمين السطر: الحاضر من عدد المنضمين وقت السيشن.
  String get ratioLabel =>
      studentsCount == 0 ? '—' : '$presentCount/$studentsCount';

  String get dateLabel {
    final at = session.startedAt;
    if (at == null) return '--/--';
    final day = at.day.toString().padLeft(2, '0');
    final month = at.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  String get timeLabel {
    final at = session.startedAt;
    if (at == null) return '--:--';
    final hour = at.hour.toString().padLeft(2, '0');
    final minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// السيشن اللي خلصت بس هي اللي بتظهر في History. في Firestore السيشن
  /// بتفضل status: active للأبد، فالقرار من expiresAt زي Live session.
  static bool hasClosed(AttendanceSessionModel session, DateTime now) {
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return true;
    return !expiresAt.isAfter(now);
  }

  /// هل الطالب كان منضم للكلاس وقت بداية السيشن دي؟
  /// الدالة دي هي الحساب الوحيد للمقام: History و Session results و التصدير
  /// بيسألوا نفس السؤال هنا، فمستحيل رقم في شاشة يختلف عن رقم في التقرير.
  /// الطالب اللي انضم بعد السيشن مش منضم فيها، واللي اتشال من الكلاس بيفضل
  /// في السيشنز القديمة زي ما كانت.
  static bool isEnrolledAt(EnrollmentModel student, DateTime? at) {
    if (at == null) return true;
    final joinedAt = student.joinedAt;
    // enrollment من غير تاريخ انضمام بيتحسب منضم من الأول، لأن ده أقدم
    // من إننا نعرف إمتى انضم.
    return joinedAt == null || !joinedAt.isAfter(at);
  }

  /// عدد الطلاب المنضمين وقت بداية السيشن.
  static int enrolledAt(List<EnrollmentModel> students, DateTime? at) {
    var count = 0;
    for (final student in students) {
      if (isEnrolledAt(student, at)) count++;
    }
    return count;
  }

  /// بتحوّل سيشنز الكلاس وسجلاته لسطور History، الأحدث الأول.
  static List<SessionHistoryModel> build({
    required List<AttendanceSessionModel> sessions,
    required List<AttendanceRecordModel> records,
    required List<EnrollmentModel> students,
    required DateTime now,
  }) {
    final bySession = <String, List<AttendanceRecordModel>>{};
    for (final record in records) {
      bySession.putIfAbsent(record.sessionId, () => []).add(record);
    }

    final closed =
    sessions.where((item) => hasClosed(item, now)).toList();
    closed.sort((left, right) {
      final a = left.startedAt;
      final b = right.startedAt;
      if (a == null && b == null) return 0;
      if (a == null) return 1;
      if (b == null) return -1;
      return b.compareTo(a);
    });

    return [
      for (final session in closed)
        _row(
          session,
          bySession[session.id] ?? const <AttendanceRecordModel>[],
          students,
        ),
    ];
  }

  static SessionHistoryModel _row(
      AttendanceSessionModel session,
      List<AttendanceRecordModel> records,
      List<EnrollmentModel> students,
      ) {
    final present = records.where((record) => record.isPresent).length;
    final rejected = records.where((record) => record.isRejected).length;
    final enrolled = enrolledAt(students, session.startedAt);
    // لو فيه سجل لطالب مش في القايمة (اتشال بعد السيشن)، المقام ميبقاش
    // أقل من السجلات نفسها.
    final total =
    enrolled < present + rejected ? present + rejected : enrolled;
    return SessionHistoryModel(
      session: session,
      studentsCount: total,
      presentCount: present,
      rejectedCount: rejected,
    );
  }
}