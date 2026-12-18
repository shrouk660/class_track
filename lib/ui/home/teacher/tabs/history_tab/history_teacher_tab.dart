import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/ui/class_details/widget/teacher_error_view.dart';
import 'package:class_track/ui/home/teacher/tabs/history_tab/view_model/history_cubit.dart';
import 'package:class_track/ui/home/teacher/tabs/history_tab/view_model/history_state.dart';
import 'package:class_track/ui/home/teacher/widget/history_content.dart';
import 'package:class_track/ui/session_results/view_model/session_results_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/resources/colors_manager.dart';
import '../../../../../data/repositories/repository_scope.dart';
import '../../widget/export_sheet.dart';

class TeacherHistoryTab extends StatefulWidget {
  const TeacherHistoryTab({super.key});

  @override
  State<TeacherHistoryTab> createState() => _TeacherHistoryTabState();
}

class _TeacherHistoryTabState extends State<TeacherHistoryTab> {
  HistoryCubit? _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cubit != null) return;
    final scope = RepositoryScope.of(context);
    _cubit = HistoryCubit(
      scope.auth,
      scope.classes,
      scope.sessions,
      scope.attendance,
    )..load();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  void _openSession(SessionHistoryModel history) {
    Navigator.of(context).pushNamed(
      RoutesManager.sessionResults,
      arguments: SessionResultsArgs(session: history.session),
    );
  }

  void _openExport() {
    final current = _cubit?.state;
    if (current is! HistoryReady) return;
    final classModel = current.selectedClass;
    if (classModel == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ExportSheet(classModel: classModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>.value(
      value: _cubit!,
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            return switch (state) {
              HistoryLoading() =>
              const Center(child: CircularProgressIndicator()),
              HistoryError(:final message) => TeacherErrorView(
                message: message,
                onRetry: () => _cubit?.load(),
              ),
              HistoryReady() => HistoryContent(
                state: state,
                onClassChanged: _cubit!.selectClass,
                onRefresh: _cubit!.refresh,
                onOpenSession: _openSession,
                onExport: _openExport,
              ),
            };
          },
        ),
      ),
    );
  }
}
