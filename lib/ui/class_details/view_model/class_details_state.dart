import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';

sealed class ClassDetailsState {}

class ClassDetailsLoading extends ClassDetailsState {}

class ClassDetailsSuccess extends ClassDetailsState {
  final ClassModel classModel;
  final List<EnrollmentModel> students;
  final int sessionsCount;
  final int selectedTab;

  ClassDetailsSuccess({
    required this.classModel,
    required this.students,
    required this.sessionsCount,
    this.selectedTab = 0,
  });

  ClassDetailsSuccess copyWith({int? selectedTab}) => ClassDetailsSuccess(
    classModel: classModel,
    students: students,
    sessionsCount: sessionsCount,
    selectedTab: selectedTab ?? this.selectedTab,
  );
}

class ClassDetailsError extends ClassDetailsState {
  final String message;

  ClassDetailsError(this.message);
}