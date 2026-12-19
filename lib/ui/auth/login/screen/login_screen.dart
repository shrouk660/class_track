import 'package:class_track/core/resources/assets_manager.dart';
import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../view_model/auth_state.dart';
import '../../widget/auth_bottom_link.dart';
import '../../widget/auth_text_field.dart';
import '../../widget/error_banner.dart';
import '../../widget/loading_child.dart';
import '../../widget/validators.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onLogin(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(_id.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          switch (state) {
            case AuthSuccess():
              {
                final route = state.user.isTeacher
                    ? RoutesManager.teacherHome
                    : RoutesManager.studentHome;
                Navigator.pushNamedAndRemoveUntil(
                    context, route, (_) => false);
              }
            default:
              {}
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          final error = switch (state) {
            AuthError(:final message) => message,
            _ => null,
          };
          final hasError = error != null;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(AssetsManager.logo, height: 36.r),
                                SizedBox(width: 10.w),
                                Text(StringsManager.appName,
                                    style: text.titleLarge),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            Text(StringsManager.welcomeBack,
                                style: text.headlineMedium),
                            SizedBox(height: 6.h),
                            Text(
                              StringsManager.loginSubtitle,
                              style: text.bodyMedium
                                  ?.copyWith(color: ColorsManager.Muted),
                            ),
                            SizedBox(height: 24.h),
                            if (error != null) ...[
                              ErrorBanner(message: error),
                              SizedBox(height: 16.h),
                            ],
                            AuthTextField(
                              label: StringsManager.universityOrStaffId,
                              controller: _id,
                              hasError: hasError,
                              validator: Validators.universityId,
                            ),
                            SizedBox(height: 16.h),
                            AuthTextField(
                              label: StringsManager.password,
                              controller: _password,
                              isPassword: true,
                              hasError: hasError,
                              textInputAction: TextInputAction.done,
                              validator: Validators.required,
                              onSubmitted: (_) => _onLogin(context),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: () => Navigator.pushNamed(
                                    context, RoutesManager.forgotPassword),
                                child: Text(StringsManager.forgotPassword),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ElevatedButton(
                              onPressed: loading ? null : () => _onLogin(context),
                              child: ButtonChild(
                                  text: StringsManager.login,
                                  loading: loading),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AuthBottomLink(
                    text: StringsManager.dontHaveAccount,
                    action: StringsManager.activateAccount,
                    onTap: () =>
                        Navigator.pushNamed(context, RoutesManager.register),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}