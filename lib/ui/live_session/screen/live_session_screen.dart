import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/resources/routes_manager.dart';
import '../../class_details/widget/teacher_circle_button.dart';
import '../../session_results/view_model/session_results_cubit.dart';
import '../view_model/live_session_cubit.dart';
import '../view_model/live_session_state.dart';
import '../widget/live_session_content.dart';

class LiveSessionScreen extends StatelessWidget {
  const LiveSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<LiveSessionCubit>();
    return Scaffold(
      backgroundColor: ColorsManager.teacherBackground,
      appBar: AppBar(
        backgroundColor: ColorsManager.teacherBackground,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          StringsManager.liveSession,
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
      body: BlocBuilder<LiveSessionCubit, LiveSessionState>(
        builder: (context, state) {
          return LiveSessionContent(
            session: cubit.session,
            state: state,
            studentsCount: cubit.studentsCount,
            onBackToClass: () => Navigator.of(context).pop(),
            onOpenResults: () => Navigator.of(context).pushNamed(
              RoutesManager.sessionResults,
              arguments: SessionResultsArgs(session: cubit.session),
            ),
          );
        },
      ),
    );
  }
}