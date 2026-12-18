import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/data/repositories/quiz_repository.dart';
import 'package:flutter/widgets.dart';

/// Holds the repositories once, from main, and hands them to screens.
/// Screens stop building FirebaseAttendanceRepository() themselves, and a
/// test can put a fake above the tree.
class RepositoryScope extends InheritedWidget {
  const RepositoryScope({
    super.key,
    required this.attendance,
    required this.quiz,
    required this.classes,
    required super.child,
  });

  final AttendanceRepository attendance;
  final QuizRepository quiz;
  final ClassRepository classes;

  /// A read that does not subscribe, so it is safe inside BlocProvider.create.
  static RepositoryScope of(BuildContext context) {
    final element =
    context.getElementForInheritedWidgetOfExactType<RepositoryScope>();
    assert(element != null, 'RepositoryScope مش موجود فوق الشجرة');
    return element!.widget as RepositoryScope;
  }

  @override
  bool updateShouldNotify(RepositoryScope oldWidget) =>
      attendance != oldWidget.attendance ||
          quiz != oldWidget.quiz ||
          classes != oldWidget.classes;
}