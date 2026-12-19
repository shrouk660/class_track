import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/session_status_model.dart';


class StudentClassModel {
  final ClassModel classModel;
  final SessionStatusModel? openSession;

  const StudentClassModel({required this.classModel, this.openSession});

  bool get hasOpenSession => openSession != null;
}