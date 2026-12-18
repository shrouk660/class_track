import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/user_model.dart';
import 'package:class_track/ui/class_details/widget/class_stat_tile.dart';
import 'package:class_track/ui/home/student/widget/language_sheet.dart';
import 'package:class_track/ui/home/student/widget/logout_button.dart';
import 'package:class_track/ui/home/student/widget/profile_menu_tile.dart';
import 'package:class_track/ui/home/teacher/tabs/home_tab/view_model/teacher_home_cubit.dart';
import 'package:class_track/ui/home/teacher/tabs/home_tab/view_model/teacher_home_state.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TeacherProfileTab extends StatelessWidget {
  const TeacherProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherHomeCubit, TeacherHomeState>(
      listener: (context, state) {
        if (state is TeacherHomeLoggedOut) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RoutesManager.logIn,
                (_) => false,
          );
        }
      },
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

  Widget _buildContent(
      BuildContext context,
      UserModel user,
      List<ClassModel> classes,
      ) {
    final studentsTotal = classes.fold<int>(
      0,
          (sum, item) => sum + item.studentCount,
    );
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 24.h),
            child: Column(
              children: [
                TeacherProfileHeader(user: user),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: ClassStatTile(
                        value: '${classes.length}',
                        label: StringsManager.classesStat,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ClassStatTile(
                        value: '$studentsTotal',
                        label: StringsManager.students,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ProfileMenuTile(
                    icon: Icons.language_rounded,
                    title: StringsManager.language,
                    value: StringsManager.currentLanguage,
                    onTap: () => showLanguageSheet(context),
                  ),
                ),
                const Spacer(),
                LogoutButton(onPressed: () => _confirmLogout(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final cubit = context.read<TeacherHomeCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(StringsManager.logout),
        content: Text(StringsManager.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(StringsManager.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: ColorsManager.Danger),
            child: Text(StringsManager.logout),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.logout();
    }
  }
}