import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../view_model/class_details_cubit.dart';
import '../view_model/class_details_state.dart';
import '../widget/class_details_content.dart';
import '../widget/teacher_circle_button.dart';
import '../widget/teacher_error_view.dart';

class ClassDetailsScreen extends StatelessWidget {
  const ClassDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      backgroundColor: ColorsManager.teacherBackground,
      appBar: AppBar(
        backgroundColor: ColorsManager.teacherBackground,
        elevation: 0,
        centerTitle: true,
        title: Text(
          StringsManager.classDetails,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Ink,
          ),
        ),
        leadingWidth: 56.w,
        leading: Padding(
          padding: EdgeInsetsDirectional.only(start: 16.w, top: 8.h, bottom: 8.h),
          child: TeacherCircleButton(
            icon: isRtl ? Icons.arrow_forward : Icons.arrow_back,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: BlocBuilder<ClassDetailsCubit, ClassDetailsState>(
        builder: (context, state) {
          return switch (state) {
            ClassDetailsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ClassDetailsError(:final message) => TeacherErrorView(
              message: message,
              onRetry: () => context.read<ClassDetailsCubit>().load(),
            ),
            ClassDetailsSuccess(
                :final classModel,
                :final students,
                :final sessionsCount,
                :final selectedTab,
            ) =>
                ClassDetailsContent(
                  classModel: classModel,
                  students: students,
                  sessionsCount: sessionsCount,
                  selectedTab: selectedTab,
                ),
          };
        },
      ),
    );
  }
}