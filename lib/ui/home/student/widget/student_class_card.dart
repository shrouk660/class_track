import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/student_class_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentClassCard extends StatelessWidget {
  const StudentClassCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  final StudentClassModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final session = item.openSession;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: session != null ? ColorsManager.Success : ColorsManager.Line,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: session != null
                    ? ColorsManager.SuccessBG
                    : ColorsManager.infoChipBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                session != null
                    ? Icons.sensors_rounded
                    : Icons.menu_book_outlined,
                size: 20.r,
                color: session != null
                    ? ColorsManager.Success
                    : ColorsManager.primaryColor,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.classModel.name,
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
                    item.classModel.semester,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            if (session != null)
              Container(
                padding:
                EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: ColorsManager.SuccessBG,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  StringsManager.openSession,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Success,
                  ),
                ),
              )
            else
              Icon(
                Icons.chevron_left_rounded,
                size: 18.r,
                color: ColorsManager.mutedLight,
              ),
          ],
        ),
      ),
    );
  }
}