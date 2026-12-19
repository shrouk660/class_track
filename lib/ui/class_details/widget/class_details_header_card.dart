import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/class_details/widget/class_stat_tile.dart';
import 'package:class_track/ui/class_details/widget/join_code_row.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClassDetailsHeaderCard extends StatelessWidget {
  const ClassDetailsHeaderCard({
    super.key,
    required this.classModel,
    required this.studentsCount,
    required this.sessionsCount,
  });

  final ClassModel classModel;
  final int studentsCount;
  final int sessionsCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            classModel.name,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            classModel.semester,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              color: ColorsManager.Muted,
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: ClassStatTile(
                  value: '$studentsCount',
                  label: StringsManager.students,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ClassStatTile(
                  value: '$sessionsCount',
                  label: StringsManager.sessions,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ClassStatTile(
                  value: '—',
                  label: StringsManager.avgAttendance,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          JoinCodeRow(joinCode: classModel.joinCode),
        ],
      ),
    );
  }
}