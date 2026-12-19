import 'package:flutter/widgets.dart';

import 'attendance_repository.dart';
import 'auth_repository.dart';
import 'class_repository.dart';
import 'quiz_repository.dart';
import 'session_repository.dart';

/// مرجع واحد لكل الـ repositories، فوق شجرة الويدجت.
class RepositoryScope extends InheritedWidget {
  const RepositoryScope({
    super.key,
    required this.auth,
    required this.classes,
    required this.sessions,
    required this.quizzes,
    required this.attendance,
    required super.child,
  });

  final AuthRepository auth;
  final ClassRepository classes;
  final SessionRepository sessions;
  final QuizRepository quizzes;
  final AttendanceRepository attendance;
  static RepositoryScope of(BuildContext context) {
    final element =
    context.getElementForInheritedWidgetOfExactType<RepositoryScope>();
    assert(element != null, 'RepositoryScope مش موجود فوق الشجرة');
    return element!.widget as RepositoryScope;
  }

  @override
  bool updateShouldNotify(RepositoryScope oldWidget) => false;
}
