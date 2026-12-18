import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/session_history_model.dart';

sealed class HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryReady extends HistoryState {
  final List<ClassModel> classes;
  final int selectedIndex;
  final List<SessionHistoryModel> sessions;
  final bool isLoadingSessions;

   HistoryReady({
    required this.classes,
    this.selectedIndex = 0,
    this.sessions = const [],
    this.isLoadingSessions = false,
  });

  bool get hasClasses => classes.isNotEmpty;

  bool get hasSessions => sessions.isNotEmpty;

  ClassModel? get selectedClass {
    if (selectedIndex < 0 || selectedIndex >= classes.length) return null;
    return classes[selectedIndex];
  }
  int get averagePercent {
    if (sessions.isEmpty) return 0;
    final total = sessions.fold<int>(0, (sum, item) => sum + item.ratePercent);
    return (total / sessions.length).round();
  }

  HistoryReady copyWith({
    int? selectedIndex,
    List<SessionHistoryModel>? sessions,
    bool? isLoadingSessions,
  }) {
    return HistoryReady(
      classes: classes,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      sessions: sessions ?? this.sessions,
      isLoadingSessions: isLoadingSessions ?? this.isLoadingSessions,
    );
  }
}

class HistoryError extends HistoryState {
  final String message;

  HistoryError(this.message);
}