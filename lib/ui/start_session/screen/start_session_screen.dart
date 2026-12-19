import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../class_details/widget/teacher_circle_button.dart';
import '../../live_session/view_model/live_session_cubit.dart';
import '../view_model/start_session_cubit.dart';
import '../view_model/start_session_state.dart';
import '../widget/start_session_content.dart';

class StartSessionScreen extends StatelessWidget {
  const StartSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return BlocListener<StartSessionCubit, StartSessionState>(
      listener: (context, state) {
        if (state is! StartSessionCreated) return;
        Navigator.of(context).pushReplacementNamed(
          RoutesManager.liveSession,
          arguments: LiveSessionArgs(
            session: state.session,
            studentsCount:
            context.read<StartSessionCubit>().classModel.studentCount,
          ),
          result: true,
        );
      },
      child: Scaffold(
        backgroundColor: ColorsManager.teacherBackground,
        appBar: AppBar(
          backgroundColor: ColorsManager.teacherBackground,
          elevation: 0,
          centerTitle: true,
          title: Text(
            StringsManager.startAttendance,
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
        body: BlocBuilder<StartSessionCubit, StartSessionState>(
          builder: (context, state) {
            return switch (state) {
              StartSessionLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              StartSessionReady ready => StartSessionContent(
                classModel: context.read<StartSessionCubit>().classModel,
                state: ready,
                onModeChanged: (mode) =>
                    context.read<StartSessionCubit>().selectMode(mode),
                onRadiusChanged: (meters) =>
                    context.read<StartSessionCubit>().selectRadius(meters),
                onDetectMockChanged: (value) =>
                    context.read<StartSessionCubit>().toggleDetectMock(value),
                onRefreshLocation: () =>
                    context.read<StartSessionCubit>().refreshLocation(),
                onStart: () => context.read<StartSessionCubit>().start(),
              ),
              StartSessionCreated() => const Center(
                child: CircularProgressIndicator(),
              ),
            };
          },
        ),
      ),
    );
  }
}
