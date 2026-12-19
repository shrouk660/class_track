import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/user_model.dart';

sealed class TeacherHomeState {}

class TeacherHomeLoading extends TeacherHomeState {}

class TeacherHomeSuccess extends TeacherHomeState {
  final UserModel user;
  final List<ClassModel> classes;

  TeacherHomeSuccess({
    required this.user,
    required this.classes,
  });
}

class TeacherHomeError extends TeacherHomeState {
  final String message;

  TeacherHomeError(this.message);
}

class TeacherHomeLoggedOut extends TeacherHomeState {}