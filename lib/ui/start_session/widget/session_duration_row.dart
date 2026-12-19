import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionDurationRow extends StatelessWidget {
  const SessionDurationRow({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: ColorsManager.primaryLightColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.timer_outlined,
              size: 17.r,
              color: ColorsManager.primaryColor,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              StringsManager.sessionDuration,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Ink,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: ColorsManager.WarningBG,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              StringsManager.durationFixed,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}