import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../view_model/auth_state.dart';
import '../widget/auth_back_button.dart';
import '../widget/auth_bottom_link.dart';
import '../widget/auth_text_field.dart';
import '../widget/error_banner.dart';
import '../widget/loading_child.dart';
import '../widget/success_banner.dart';
import '../widget/validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  void _onSend(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().sendResetLink(_id.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(StringsManager.resetPassword),
        leading: const AuthBackButton(),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          bool loading = false;
          String? error;
          String? success;
          switch (state) {
            case AuthInitial():
              {}
            case AuthLoading():
              {
                loading = true;
              }
            case AuthError():
              {
                error = state.message;
              }
            case AuthSuccess():
              {}
            case AuthResetEmailSent():
              {
                success = StringsManager.resetEmailSent;
              }
          }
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
                            Text(StringsManager.resetPassword,
                                style: text.titleLarge),
                            SizedBox(height: 4.h),
                            Text(StringsManager.resetPasswordSubtitle,
                                style: text.bodySmall),
                            SizedBox(height: 20.h),
                            if (error != null) ...[
                              ErrorBanner(message: error),
                              SizedBox(height: 16.h),
                            ],
                            if (success != null) ...[
                              SuccessBanner(message: success),
                              SizedBox(height: 16.h),
                            ],
                            AuthTextField(
                              label: StringsManager.universityOrStaffId,
                              controller: _id,
                              hasError: error != null,
                              textInputAction: TextInputAction.done,
                              validator: Validators.universityId,
                              onSubmitted: (_) => _onSend(context),
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton(
                              onPressed:
                              loading ? null : () => _onSend(context),
                              child: ButtonChild(
                                  text: StringsManager.sendResetLink,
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
