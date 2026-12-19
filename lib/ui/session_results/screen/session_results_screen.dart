import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../class_details/widget/teacher_circle_button.dart';
import '../../class_details/widget/teacher_error_view.dart';
import '../view_model/session_results_cubit.dart';
import '../view_model/session_results_state.dart';
import '../widget/session_results_content.dart';

class SessionResultsScreen extends StatelessWidget {
  const SessionResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<SessionResultsCubit>();
    return Scaffold(
      backgroundColor: ColorsManager.teacherBackground,
      appBar: AppBar(
        backgroundColor: ColorsManager.teacherBackground,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          StringsManager.sessionResults,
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
      body: BlocBuilder<SessionResultsCubit, SessionResultsState>(
        builder: (context, state) {
          if (state is SessionResultsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SessionResultsError) {
            return TeacherErrorView(
              message: state.message,
              onRetry: () => cubit.load(),
            );
          }
          if (state is SessionResultsReady) {
            return SessionResultsContent(
              session: cubit.session,
              state: state,
              onFilterChanged: cubit.selectFilter,
              onRefresh: cubit.load,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}