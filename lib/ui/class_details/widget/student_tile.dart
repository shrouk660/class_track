import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/initials.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentTile extends StatelessWidget {
  const StudentTile({
    super.key,
    required this.enrollment,
    this.attendancePercent,
  });
  final EnrollmentModel enrollment;
  final String? attendancePercent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: ColorsManager.infoChipBg,
              shape: BoxShape.circle,
            ),
            child: Text(
              initialsOf(enrollment.studentName),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.primaryColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enrollment.studentName,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  StringsManager.idValue(enrollment.studentId),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            attendancePercent ?? '—',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.Success,
            ),
          ),
        ],
      ),
    );
  }
}