import 'package:class_track/model/session_result_model.dart';

sealed class SessionResultsState {}

class SessionResultsLoading extends SessionResultsState {}

class SessionResultsReady extends SessionResultsState {
  final List<SessionResultModel> results;
  final int filter;

   SessionResultsReady({required this.results, this.filter = 0});

  static const int allFilter = 0;
  static const int presentFilter = 1;
  static const int rejectedFilter = 2;
  static const int absentFilter = 3;

  int get presentCount =>
      results.where((result) => result.isPresent).length;

  int get rejectedCount =>
      results.where((result) => result.isRejected).length;

  int get absentCount => results.where((result) => result.isAbsent).length;

  List<SessionResultModel> get rejected =>
      results.where((result) => result.isRejected).toList();

  List<SessionResultModel> get visible {
    if (filter == presentFilter) {
      return results.where((result) => result.isPresent).toList();
    }
    if (filter == rejectedFilter) {
      return results.where((result) => result.isRejected).toList();
    }
    if (filter == absentFilter) {
      return results.where((result) => result.isAbsent).toList();
    }
    return results;
  }

  SessionResultsReady copyWith({int? filter}) {
    return SessionResultsReady(
      results: results,
      filter: filter ?? this.filter,
    );
  }
}

class SessionResultsError extends SessionResultsState {
  final String message;

  SessionResultsError(this.message);
}