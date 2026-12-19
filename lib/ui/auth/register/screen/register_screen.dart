import 'package:class_track/core/resources/routes_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../view_model/auth_state.dart';
import '../../widget/auth_back_button.dart';
import '../../widget/auth_bottom_link.dart';
import '../../widget/auth_text_field.dart';
import '../../widget/error_banner.dart';
import '../../widget/loading_child.dart';
import '../../widget/validators.dart';

/// "Activate account" screen.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _onActivate(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().activate(
      name: _name.text.trim(),
      id: _id.text.trim(),
      email: _email.text.trim().toLowerCase(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(StringsManager.activateAccount),
        leading: const AuthBackButton(),
      ),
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

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(top: 12.h, bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(StringsManager.activateYourAccount,
                                style: text.titleLarge),
                            SizedBox(height: 4.h),
                            Text(StringsManager.activateSubtitle,
                                style: text.bodySmall),
                            SizedBox(height: 20.h),
                            if (error != null) ...[
                              ErrorBanner(message: error),
                              SizedBox(height: 16.h),
                            ],
                            AuthTextField(
                              label: StringsManager.fullName,
                              controller: _name,
                              keyboardType: TextInputType.name,
                              validator: Validators.required,
                            ),
                            SizedBox(height: 14.h),
                            AuthTextField(
                              label: StringsManager.universityOrStaffId,
                              controller: _id,
                              validator: Validators.universityId,
                            ),
                            SizedBox(height: 14.h),
                            AuthTextField(
                              label: StringsManager.email,
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.email,
                            ),
                            SizedBox(height: 14.h),
                            AuthTextField(
                              label: StringsManager.password,
                              hint: StringsManager.passwordHint,
                              controller: _password,
                              isPassword: true,
                              validator: Validators.password,
                            ),
                            SizedBox(height: 14.h),
                            AuthTextField(
                              label: StringsManager.confirmPassword,
                              hint: StringsManager.confirmPasswordHint,
                              controller: _confirm,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              validator: (v) =>
                                  Validators.confirmPassword(v, _password.text),
                              onSubmitted: (_) => _onActivate(context),
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton(
                              onPressed:
                              loading ? null : () => _onActivate(context),
                              child: ButtonChild(
                                  text: StringsManager.activateAccount,
                                  loading: loading),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AuthBottomLink(
                    text: StringsManager.alreadyHaveAccount,
                    action: StringsManager.login,
                    onTap: () => Navigator.maybePop(context),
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