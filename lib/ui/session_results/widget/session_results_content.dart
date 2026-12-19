import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/ui/session_results/widget/session_result_notes.dart';
import 'package:class_track/ui/session_results/widget/session_result_row.dart';
import 'package:class_track/ui/session_results/widget/session_results_header_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../class_details/widget/class_details_segmented.dart';
import '../../class_details/widget/class_stat_tile.dart';
import '../view_model/session_results_state.dart';

class SessionResultsContent extends StatelessWidget {
  const SessionResultsContent({
    super.key,
    required this.session,
    required this.state,
    required this.onFilterChanged,
    required this.onRefresh,
  });

  final AttendanceSessionModel session;
  final SessionResultsReady state;
  final ValueChanged<int> onFilterChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final visible = state.visible;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        children: [
          SessionResultsHeaderCard(session: session),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: ClassStatTile(
                  value: '${state.presentCount}',
                  label: StringsManager.present,
                  valueColor: ColorsManager.Success,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ClassStatTile(
                  value: '${state.rejectedCount}',
                  label: StringsManager.rejected,
                  valueColor: ColorsManager.Danger,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ClassStatTile(
                  value: '${state.absentCount}',
                  label: StringsManager.absent,
                  valueColor: ColorsManager.Muted,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ClassDetailsSegmented(
            index: state.filter,
            labels: [
              StringsManager.allFilter,
              StringsManager.present,
              StringsManager.rejected,
              StringsManager.absent,
            ],
            onChanged: onFilterChanged,
          ),
          SizedBox(height: 14.h),
          if (visible.isEmpty)
            const _EmptyResults()
          else ...[
            const _TableHeader(),
            SizedBox(height: 8.h),
            for (final result in visible) ...[
              SessionResultRow(result: result),
              SizedBox(height: 8.h),
            ],
            if (state.rejected.isNotEmpty) ...[
              SizedBox(height: 4.h),
              SessionResultNotes(rejected: state.rejected),
            ],
          ],
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 11.sp,
      fontWeight: FontWeight.w600,
      color: ColorsManager.Muted,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(StringsManager.studentColumn, style: style),
          ),
          SizedBox(width: 6.w),
          Expanded(
            flex: 2,
            child: Text(
              StringsManager.distanceColumn,
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              StringsManager.scoreColumn,
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(StringsManager.statusColumn, style: style),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 28.r,
            color: ColorsManager.mutedLight,
          ),
          SizedBox(height: 10.h),
          Text(
            StringsManager.noSessionRecords,
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.noSessionRecordsHint,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.Muted,
            ),
          ),
        ],
      ),
    );
  }
}