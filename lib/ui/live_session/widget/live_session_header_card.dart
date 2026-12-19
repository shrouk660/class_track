import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveSessionHeaderCard extends StatelessWidget {
  const LiveSessionHeaderCard({
    super.key,
    required this.session,
    required this.hasEnded,
  });

  final AttendanceSessionModel session;
  final bool hasEnded;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.className,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        color: ColorsManager.Ink,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${StringsManager.sessionLabel} ${session.sessionNumber}',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13.sp,
                        color: ColorsManager.Muted,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(hasEnded: hasEnded),
            ],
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.hasEnded});

  final bool hasEnded;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: hasEnded ? ColorsManager.mutedLight : ColorsManager.SuccessBG,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        hasEnded ? StringsManager.statusClosed : StringsManager.statusActive,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: hasEnded ? ColorsManager.Muted : ColorsManager.Success,
        ),
      ),
    );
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