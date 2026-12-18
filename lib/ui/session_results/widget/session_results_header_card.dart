import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionResultsHeaderCard extends StatelessWidget {
  const SessionResultsHeaderCard({super.key, required this.session});

  final AttendanceSessionModel session;

  String get _date {
    final at = session.startedAt;
    if (at == null) return '--/--';
    final day = at.day.toString().padLeft(2, '0');
    final month = at.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  String get _time {
    final at = session.startedAt;
    if (at == null) return '--:--';
    final hour = at.hour.toString().padLeft(2, '0');
    final minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  session.className,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 17.sp,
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
                  color: ColorsManager.mutedLight,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  StringsManager.statusClosed,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Muted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '${session.sessionNumber} · $_date · $_time',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              color: ColorsManager.Muted,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _MetaChip(
                icon: _modeIcon(session.mode),
                label: _modeLabel(session.mode),
              ),
              SizedBox(width: 8.w),
              _MetaChip(
                icon: Icons.my_location_rounded,
                label: StringsManager.metersValue(session.radiusMeters),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData _modeIcon(String mode) {
  switch (mode) {
    case 'quiz':
      return Icons.quiz_outlined;
    default:
      return Icons.touch_app_outlined;
  }
}

String _modeLabel(String mode) {
  switch (mode) {
    case 'quiz':
      return StringsManager.modeQuiz;
    default:
      return StringsManager.modePunchIn;
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: ColorsManager.infoChipBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: ColorsManager.primaryColor),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}