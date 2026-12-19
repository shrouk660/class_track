import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendanceRateChart extends StatelessWidget {
  const AttendanceRateChart({
    super.key,
    required this.sessions,
    required this.averagePercent,
  });
  final List<SessionHistoryModel> sessions;
  final int averagePercent;
  static const int maxBars = 6;
  static const double _chartHeight = 96;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final chronological = sessions.reversed.toList();
    final recent = chronological.length > maxBars
        ? chronological.sublist(chronological.length - maxBars)
        : chronological;
    final offset = sessions.length - recent.length;

    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  StringsManager.attendanceRatePerSession,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Ink,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: ColorsManager.SuccessBG,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  StringsManager.averagePercent(averagePercent),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Success,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            height: _chartHeight.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < recent.length; i++)
                  Expanded(
                    child: _Bar(
                      label: 'S${offset + i + 1}',
                      percent: recent[i].ratePercent,
                      isWeak: recent[i].isWeak,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            StringsManager.attendanceRateBasis,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.4,
              color: ColorsManager.Muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.percent,
    required this.isWeak,
  });

  final String label;
  final int percent;
  final bool isWeak;
  static const double _barArea = 64;

  @override
  Widget build(BuildContext context) {
    final height = percent <= 0 ? 4.0 : (percent / 100) * _barArea;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 22.w,
          height: height.h,
          decoration: BoxDecoration(
            color: isWeak ? ColorsManager.Warning : ColorsManager.primaryColor,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            color: ColorsManager.Muted,
          ),
        ),
      ],
    );
  }
}