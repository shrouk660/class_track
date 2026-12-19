import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmptyClassesView extends StatelessWidget {
  const EmptyClassesView({
    super.key,
    required this.onCreateClass,
  });

  final VoidCallback onCreateClass;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26.r,
            backgroundColor: ColorsManager.infoChipBg,
            child: Icon(
              Icons.menu_book_outlined,
              size: 26.r,
              color: ColorsManager.primaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            StringsManager.noClassesYet,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.Ink,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.noClassesHint,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.Muted,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          FilledButton(
            onPressed: onCreateClass,
            child: Text(StringsManager.newClass),
          ),
        ],
      ),
    );
  }
}
