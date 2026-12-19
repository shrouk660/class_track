import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StartSessionClassCard extends StatelessWidget {
  const StartSessionClassCard({
    super.key,
    required this.classModel,
  });

  final ClassModel classModel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: ColorsManager.primaryLightColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.school_outlined,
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
                  StringsManager.classLabel,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.sp,
                    color: ColorsManager.mutedLight,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  classModel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}