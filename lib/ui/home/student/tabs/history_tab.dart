import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/firebase_attendance_repository.dart';
import 'package:class_track/data/repositories/firebase_class_repository.dart';
import 'package:class_track/model/student_attendance_model.dart';
import 'package:class_track/ui/home/student/view_model/student_history_cubit.dart';
import 'package:class_track/ui/home/student/view_model/student_history_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/repository_scope.dart';

class StudentHistoryTab extends StatelessWidget {
  const StudentHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StudentHistoryCubit(
        RepositoryScope.of(context).attendance,
        RepositoryScope.of(context).classes,
      )..load(),
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<StudentHistoryCubit, StudentHistoryState>(
          builder: (context, state) {
            final textTheme = Theme.of(context).textTheme;
            return switch (state) {
              StudentHistoryLoading() =>
              const Center(child: CircularProgressIndicator()),
              StudentHistoryError(:final message) => Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(message, textAlign: TextAlign.center),
                ),
              ),
              StudentHistoryReady() => RefreshIndicator(
                onRefresh: () =>
                    context.read<StudentHistoryCubit>().load(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding:
                  EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
                  children: [
                    Text(
                      StringsManager.myAttendance,
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorsManager.Ink,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    _SummaryCard(state: state),
                    SizedBox(height: 18.h),
                    if (!state.hasRecords)
                      Text(
                        StringsManager.noHistorySessions,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13.sp,
                          color: ColorsManager.Muted,
                        ),
                      )
                    else
                      for (final record in state.records)
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: _RecordRow(record: record),
                        ),
                  ],
                ),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});

  final StudentHistoryReady state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Row(
        children: [
          Text(
            '${state.attendancePercent}%',
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.primaryColor,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringsManager.overallAttendance,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Muted,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  StringsManager.sessionsAttended(
                    state.attendedCount,
                    state.records.length,
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Ink,
                  ),
                ),
                if (state.rejectedCount > 0)
                  Text(
                    StringsManager.rejectedCount(state.rejectedCount),
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Danger,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final StudentAttendanceModel record;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = record.isPresent ? ColorsManager.Success : ColorsManager.Danger;
    final background =
    record.isPresent ? ColorsManager.SuccessBG : ColorsManager.DangerBG;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.className,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Ink,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${record.dateLabel} · ${record.timeLabel}',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Muted,
                  ),
                ),
                if (record.hasScore)
                  Text(
                    StringsManager.scoreOutOf(
                      record.quizScore!,
                      record.quizTotal!,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.primaryColor,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              record.isPresent ? StringsManager.present : StringsManager.rejected,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}