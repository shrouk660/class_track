import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }
  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // TODO: context.read<AuthCubit>().sendResetLink(_id.text.trim());
  }
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(StringsManager.resetPassword),
        leading: const AuthBackButton(),
      ),
      body: SafeArea(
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
                        if (_error != null) ...[
                          ErrorBanner(message: _error!),
                          SizedBox(height: 16.h),
                        ],
                        if (_success != null) ...[
                          SuccessBanner(message: _success!),
                          SizedBox(height: 16.h),
                        ],
                        AuthTextField(
                          label: StringsManager.universityOrStaffId,
                          controller: _id,
                          hasError: _error != null,
                          textInputAction: TextInputAction.done,
                          validator: Validators.universityId,
                          onSubmitted: (_) => _submit(),
                        ),
                        SizedBox(height: 20.h),
                        ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          child: ButtonChild(
                              text: StringsManager.sendResetLink,
                              loading: _loading),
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
      ),
    );
  }
}
