import 'package:class_track/model/user_model.dart';

sealed class StudentHomeState {}

class StudentHomeLoading extends StudentHomeState {}

class StudentHomeSuccess extends StudentHomeState {
  final UserModel user;
  final bool locationAllowed;

  StudentHomeSuccess({required this.user, required this.locationAllowed});
}

class StudentHomeError extends StudentHomeState {
  final String message;

  StudentHomeError(this.message);
}

class StudentHomeLoggedOut extends StudentHomeState {}