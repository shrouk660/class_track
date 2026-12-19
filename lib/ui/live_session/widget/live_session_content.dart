import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/ui/auth/widget/error_banner.dart';
import 'package:class_track/ui/live_session/widget/live_record_tile.dart';
import 'package:class_track/ui/live_session/widget/live_session_header_card.dart';
import 'package:class_track/ui/live_session/widget/session_countdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../class_details/widget/class_stat_tile.dart';
import '../view_model/live_session_state.dart';

class LiveSessionContent extends StatelessWidget {
  const LiveSessionContent({
    super.key,
    required this.session,
    required this.state,
    required this.studentsCount,
    required this.onBackToClass,
    required this.onOpenResults,
  });
  final VoidCallback onOpenResults;
  final AttendanceSessionModel session;
  final LiveSessionState state;
  final int studentsCount;
  final VoidCallback onBackToClass;

  String get _closesAt {
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return '--:--';
    final hour = expiresAt.hour.toString().padLeft(2, '0');
    final minute = expiresAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LiveSessionHeaderCard(
                  session: session,
                  hasEnded: state.hasEnded,
                ),
                SizedBox(height: 18.h),
                Center(
                  child: SessionCountdown(
                    remainingSeconds: state.remainingSeconds,
                    durationSeconds: session.durationSeconds,
                  ),
                ),
                SizedBox(height: 8.h),
                Center(
                  child: Text(
                    '${StringsManager.closesAt} $_closesAt',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    Expanded(
                      child: ClassStatTile(
                        value: '${state.presentCount}',
                        label: StringsManager.present,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ClassStatTile(
                        value: '${state.rejectedCount}',
                        label: StringsManager.rejected,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ClassStatTile(
                        value: '${state.absentCount(studentsCount)}',
                        label: StringsManager.absent,

                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _SectionLabel(StringsManager.checkedIn),
                SizedBox(height: 10.h),
                if (state.recordsError != null)
                  ErrorBanner(message: state.recordsError!)
                else if (state.isLoadingRecords)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    child: const Center(child: CircularProgressIndicator()),
                  )
                else if (state.records.isEmpty)
                    _EmptyRecords()
                  else
                    for (final record in state.records) ...[
                      LiveRecordTile(record: record),
                      SizedBox(height: 10.h),
                    ],
                if (state.hasEnded) ...[
                  SizedBox(height: 6.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: ColorsManager.mutedLight,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      StringsManager.sessionClosedNote,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: ColorsManager.Muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (state.hasEnded)
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: onOpenResults,
                      child: Text(StringsManager.sessionResults),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: OutlinedButton(
                      onPressed: onBackToClass,
                      child: Text(StringsManager.backToClass),
                    ),
                  ),
                ],
              ),
            ),
          ),

      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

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
            Icons.person_search_outlined,
            size: 28.r,
            color: ColorsManager.mutedLight,
          ),
          SizedBox(height: 10.h),
          Text(
            StringsManager.noLiveRecords,
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.liveRecordsHint,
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