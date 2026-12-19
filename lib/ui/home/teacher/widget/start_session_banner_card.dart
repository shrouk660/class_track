import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StartSessionBannerCard extends StatelessWidget {
  const StartSessionBannerCard({
    super.key,
    required this.onStartPressed,
  });

  final VoidCallback? onStartPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: ColorsManager.teacherNavy,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsManager.readyForClass,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              color: ColorsManager.white.withValues(alpha: 0.70),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            StringsManager.startAttendanceSession,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 18.sp,
              color: ColorsManager.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.startAttendanceHint,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.white.withValues(alpha: 0.60),
            ),
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: onStartPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsManager.white,
              foregroundColor: ColorsManager.primaryColor,
              disabledBackgroundColor:
                  ColorsManager.white.withValues(alpha: 0.75),
              disabledForegroundColor:
                  ColorsManager.primaryColor.withValues(alpha: 0.5),
              minimumSize: Size(double.infinity, 44.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              textStyle: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow_rounded, size: 20.r),
                SizedBox(width: 6.w),
                Text(StringsManager.startAttendance),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
