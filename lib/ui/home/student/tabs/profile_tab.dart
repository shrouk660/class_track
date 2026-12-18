import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/user_model.dart';
import 'package:class_track/ui/home/student/view_model/student_home_cubit.dart';
import 'package:class_track/ui/home/student/view_model/student_home_state.dart';
import 'package:class_track/ui/home/student/widget/logout_button.dart';
import 'package:class_track/ui/home/student/widget/profile_header.dart';
import 'package:class_track/ui/home/student/widget/profile_menu_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widget/language_sheet.dart';

class StudentProfileTab extends StatelessWidget {
  const StudentProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentHomeCubit, StudentHomeState>(
      listener: (context, state) {
        switch (state) {
          case StudentHomeLoggedOut():
            {
              Navigator.pushNamedAndRemoveUntil(
                context,
                RoutesManager.logIn,
                    (_) => false,
              );
            }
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
            StudentHomeSuccess() =>
                _buildContent(context, state.user, state.locationAllowed),
          },
        );
      },
    );
  }
  Widget _buildContent(
      BuildContext context, UserModel user, bool locationAllowed) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 24.h),
            child: Column(
              children: [
                ProfileHeader(user: user),
                SizedBox(height: 24.h),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ProfileMenuTile(
                        icon: Icons.notifications_none_rounded,
                        title: StringsManager.notifications,
                        onTap: () {
                          // TODO: notifications screen
                        },
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        icon: Icons.location_on_outlined,
                        title:
                        '${StringsManager.locationPermission} · ${locationAllowed ? StringsManager.permissionAllowed : StringsManager.permissionDenied}',
                        onTap: () =>
                            context.read<StudentHomeCubit>().requestLocation(),
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        icon: Icons.menu_book_outlined,
                        title: StringsManager.joinAnotherClass,
                        onTap: () async {
                          final joined = await Navigator.of(context).pushNamed(
                            RoutesManager.joinClass,
                          );
                          if (joined == true && context.mounted) {
                            context.read<StudentHomeCubit>().loadUser();
                          }
                        },
                      ),
                      const Divider(),
                      ProfileMenuTile(
                        icon: Icons.language_rounded,
                        title: StringsManager.language,
                        value: StringsManager.currentLanguage,
                        onTap: () => showLanguageSheet(context),
                      ),
                    ],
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
    if (confirmed == true && context.mounted) {
      context.read<StudentHomeCubit>().logout();
    }
  }
}