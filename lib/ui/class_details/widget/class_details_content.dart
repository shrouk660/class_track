import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/ui/class_details/widget/class_details_header_card.dart';
import 'package:class_track/ui/class_details/widget/class_details_segmented.dart';
import 'package:class_track/ui/class_details/widget/student_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/resources/routes_manager.dart';
import '../view_model/class_details_cubit.dart';

class ClassDetailsContent extends StatelessWidget {
  const ClassDetailsContent({
    super.key,
    required this.classModel,
    required this.students,
    required this.sessionsCount,
    required this.selectedTab,
  });

  final ClassModel classModel;
  final List<EnrollmentModel> students;
  final int sessionsCount;
  final int selectedTab;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ClassDetailsCubit>().load(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClassDetailsHeaderCard(
                    classModel: classModel,
                    studentsCount: students.length,
                    sessionsCount: sessionsCount,
                  ),
                  SizedBox(height: 14.h),
                  ClassDetailsSegmented(
                    index: selectedTab,
                    labels: [
                      StringsManager.students,
                      StringsManager.sessions,
                    ],
                    onChanged: (i) =>
                        context.read<ClassDetailsCubit>().selectTab(i),
                  ),
                  SizedBox(height: 14.h),
                  if (selectedTab == 0 && students.isNotEmpty)
                    for (final student in students)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: StudentTile(enrollment: student),
                      )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: Center(
                        child: Text(
                          StringsManager.noResults,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: ColorsManager.Muted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: () async {
                      final started = await Navigator.of(context).pushNamed(
                        RoutesManager.startSession,
                        arguments: classModel,
                      );
                      if (started == true && context.mounted) {
                        context.read<ClassDetailsCubit>().load();
                      }
                    },
                    child: Text(StringsManager.startAttendanceSessionBtn),
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pushNamed(
                      RoutesManager.quizBuilder,
                      arguments: classModel.id,
                    ),
                    child: Text(StringsManager.quizQuestions),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}