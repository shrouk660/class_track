import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TeacherClassCard extends StatelessWidget {
  const TeacherClassCard({
    super.key,
    required this.classModel,
    required this.onTap,
  });

  final ClassModel classModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return TeacherCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: ColorsManager.infoChipBg,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  size: 20.r,
                  color: ColorsManager.primaryColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classModel.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.Ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${classModel.semester} · ${StringsManager.studentsCount(classModel.studentCount)}',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13.sp,
                        color: ColorsManager.Muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                size: 20.r,
                color: ColorsManager.mutedLight,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(color: ColorsManager.absentBg),
          SizedBox(height: 10.h),
          Row(
            children: [
              Text(
                StringsManager.joinCode,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: ColorsManager.Muted,
                ),
              ),
              const Spacer(),
              Text(
                classModel.joinCode,
                style: textTheme.labelMedium?.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorsManager.primaryColor,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
