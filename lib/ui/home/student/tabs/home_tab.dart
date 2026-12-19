import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/student_class_model.dart';
import 'package:class_track/ui/home/student/view_model/student_home_cubit.dart';
import 'package:class_track/ui/home/student/view_model/student_home_state.dart';
import 'package:class_track/ui/home/student/widget/student_class_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../punch_in_screen/screen/punch_in_screen.dart';
import '../../../student_quiz/screen/student_quiz_screen.dart';

class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({super.key});

  Future<void> _openPunchIn(BuildContext context, StudentClassModel item) async {
    final session = item.openSession;
    if (session == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(StringsManager.noOpenSession)),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => session.mode == 'quiz'
            ? StudentQuizScreen(session: session)
            : PunchInScreen(session: session),
      ),
    );
    if (context.mounted) {
      context.read<StudentHomeCubit>().loadUser();
    }
  }

  Future<void> _openJoin(BuildContext context) async {
    final joined =
    await Navigator.of(context).pushNamed(RoutesManager.joinClass);
    if (joined == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(StringsManager.joinedSuccessfully)),
      );
      context.read<StudentHomeCubit>().loadUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentHomeCubit, StudentHomeState>(
      listener: (context, state) {
        switch (state) {
          case StudentHomeLoggedOut():
            Navigator.pushNamedAndRemoveUntil(
              context,
              RoutesManager.logIn,
                  (_) => false,
            );
          default:
            {}
        }
      },
      builder: (context, state) {
        return SafeArea(
          bottom: false,
          child: switch (state) {
            StudentHomeLoading() || StudentHomeLoggedOut() => const Center(
              child: CircularProgressIndicator(),
            ),
            StudentHomeError() => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    SizedBox(height: 16.h),
                    OutlinedButton(
                      onPressed: () =>
                          context.read<StudentHomeCubit>().loadUser(),
                      child: Text(StringsManager.retry),
                    ),
                  ],
                ),
              ),
            ),
            StudentHomeSuccess() => _buildContent(context, state),
          },
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, StudentHomeSuccess state) {
    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: () => context.read<StudentHomeCubit>().loadUser(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
        children: [
          Text(
            StringsManager.hiName(state.user.name),
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            StringsManager.studentIdValue(state.user.id),
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              color: ColorsManager.Muted,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Text(
                StringsManager.myClasses,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorsManager.Ink,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _openJoin(context),
                child: Text(
                  StringsManager.joinClassWithCode,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOut,
              transitionBuilder: (child, animation) => SizeTransition(
                sizeFactor: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: state.classWithOpenSession == null
                  ? const SizedBox.shrink(key: ValueKey('no-session'))
                  : Container(
                key: ValueKey(
                  state.classWithOpenSession!.openSession!.sessionId,
                ),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: ColorsManager.SuccessBG,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: ColorsManager.Success),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.sensors_rounded,
                      size: 18.r,
                      color: ColorsManager.Success,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            StringsManager.sessionActiveBanner,
                            style: textTheme.titleSmall?.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: ColorsManager.Ink,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            StringsManager.sessionBannerBody(
                              state.classWithOpenSession!.openSession!.teacherName,
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              color: ColorsManager.Muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
          if (state.classes.isEmpty)
            _EmptyStudentClasses(onJoin: () => _openJoin(context))
          else
            for (final item in state.classes)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: StudentClassCard(
                  item: item,
                  onTap: () => _openPunchIn(context, item),
                ),
              ),
        ],
      ),
    );
  }
}

class _EmptyStudentClasses extends StatelessWidget {
  const _EmptyStudentClasses({required this.onJoin});

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ColorsManager.Line),
      ),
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
            onPressed: onJoin,
            child: Text(StringsManager.joinClassWithCode),
          ),
        ],
      ),
    );
  }
}