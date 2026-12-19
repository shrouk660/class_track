import 'package:class_track/model/student_class_model.dart';
import 'package:class_track/model/user_model.dart';

sealed class StudentHomeState {}

class StudentHomeLoading extends StudentHomeState {}

class StudentHomeSuccess extends StudentHomeState {
  final UserModel user;
  final bool locationAllowed;
  final List<StudentClassModel> classes;

   StudentHomeSuccess({
    required this.user,
    required this.locationAllowed,
    this.classes = const [],
  });

  bool get hasClasses => classes.isNotEmpty;
  StudentClassModel? get classWithOpenSession {
    for (final item in classes) {
      if (item.hasOpenSession) return item;
    }
    return null;
  }

  StudentHomeSuccess copyWith({
    bool? locationAllowed,
    List<StudentClassModel>? classes,
  }) {
    return StudentHomeSuccess(
      user: user,
      locationAllowed: locationAllowed ?? this.locationAllowed,
      classes: classes ?? this.classes,
    );
  }
}

class StudentHomeError extends StudentHomeState {
  final String message;

  StudentHomeError(this.message);
}

class StudentHomeLoggedOut extends StudentHomeState {}