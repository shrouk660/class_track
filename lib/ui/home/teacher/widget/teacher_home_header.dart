import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TeacherHomeHeader extends StatelessWidget {
  const TeacherHomeHeader({
    super.key,
    required this.teacherName,
  });

  final String teacherName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StringsManager.goodMorning,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: ColorsManager.Muted,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                teacherName,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorsManager.Ink,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ColorsManager.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.notifications_none_rounded,
            size: 22.r,
            color: ColorsManager.Ink,
          ),
        ),
      ],
    );
  }
}
