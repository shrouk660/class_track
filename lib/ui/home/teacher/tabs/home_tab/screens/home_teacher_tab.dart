import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/user_model.dart';
import 'package:class_track/ui/home/teacher/widget/empty_classes_view.dart';
import 'package:class_track/ui/home/teacher/widget/start_session_banner_card.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_class_card.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_home_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../view_model/teacher_home_cubit.dart';
import '../view_model/teacher_home_state.dart';

class TeacherHomeTab extends StatelessWidget {
  const TeacherHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TeacherHomeCubit, TeacherHomeState>(
      builder: (context, state) {
        return SafeArea(
          bottom: false,
          child: switch (state) {
            TeacherHomeLoading() || TeacherHomeLoggedOut() => const Center(
              child: CircularProgressIndicator(),
            ),
            TeacherHomeError(:final message) => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    SizedBox(height: 16.h),
                    OutlinedButton(
                      onPressed: () =>
                          context.read<TeacherHomeCubit>().loadHome(),
                      child: Text(StringsManager.retry),
                    ),
                  ],
                ),
              ),
            ),
            TeacherHomeSuccess(:final user, :final classes) =>
                _buildContent(context, user, classes),
          },
        );
      },
    );
  }

  Future<void> _openCreateClass(BuildContext context) async {
    final created = await Navigator.of(context).pushNamed(
      RoutesManager.createClass,
    );
    if (created == true && context.mounted) {
      context.read<TeacherHomeCubit>().loadHome();
    }
  }

  Widget _buildContent(
      BuildContext context,
      UserModel user,
      List<ClassModel> classes,
      ) {
    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: () => context.read<TeacherHomeCubit>().loadHome(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TeacherHomeHeader(teacherName: user.name),
            SizedBox(height: 18.h),
            StartSessionBannerCard(
              onStartPressed: () {
                if (classes.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(StringsManager.noClassesYet)),
                  );
                  return;
                }
                _pickClassAndStart(context, classes);
              },
            ),
            SizedBox(height: 22.h),
            Row(
              children: [
                Text(
                  StringsManager.myClasses,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Ink,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _openCreateClass(context),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(StringsManager.newClass),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            if (classes.isEmpty)
              EmptyClassesView(
                onCreateClass: () => _openCreateClass(context),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: classes.length,
                separatorBuilder: (_, _) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  return TeacherClassCard(
                    classModel: classes[index],
                    onTap: () => Navigator.of(context).pushNamed(
                      RoutesManager.classDetails,
                      arguments: classes[index],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  Future<void> _pickClassAndStart(
      BuildContext context,
      List<ClassModel> classes,
      ) async {
    if (classes.length == 1) {
      await _openStartSession(context, classes.first);
      return;
    }

    final picked = await showModalBottomSheet<ClassModel>(
      context: context,
      backgroundColor: ColorsManager.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 14.h),
              Text(
                StringsManager.myClasses,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorsManager.Ink,
                ),
              ),
              SizedBox(height: 6.h),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in classes)
                      ListTile(
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorsManager.Ink,
                          ),
                        ),
                        subtitle: Text(
                          item.semester,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.sp,
                            color: ColorsManager.mutedLight,
                          ),
                        ),
                        trailing: Icon(
                          Icons.play_arrow_rounded,
                          size: 20.r,
                          color: ColorsManager.primaryColor,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(item),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );

    if (picked == null || !context.mounted) return;
    await _openStartSession(context, picked);
  }

  Future<void> _openStartSession(
      BuildContext context,
      ClassModel classModel,
      ) async {
    final started = await Navigator.of(context).pushNamed(
      RoutesManager.startSession,
      arguments: classModel,
    );
    if (started == true && context.mounted) {
      context.read<TeacherHomeCubit>().loadHome();
    }
  }
}
