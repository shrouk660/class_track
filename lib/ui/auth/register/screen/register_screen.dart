import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widget/auth_back_button.dart';
import '../../widget/auth_bottom_link.dart';
import '../../widget/auth_text_field.dart';
import '../../widget/error_banner.dart';
import '../../widget/loading_child.dart';
import '../../widget/validators.dart';

/// UI only. "Activate account" screen. Plug your Cubit into [_submit].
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

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // TODO: context.read<AuthCubit>().activate(
    //   _name.text.trim(), _id.text.trim(), _email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(StringsManager.activateAccount),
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
                        Text(StringsManager.activateYourAccount,
                            style: text.titleLarge),
                        SizedBox(height: 4.h),
                        Text(StringsManager.activateSubtitle,
                            style: text.bodySmall),
                        SizedBox(height: 20.h),
                        if (_error != null) ...[
                          ErrorBanner(message: _error!),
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
                          onSubmitted: (_) => _submit(),
                        ),
                        SizedBox(height: 20.h),
                        ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          child: ButtonChild(text: StringsManager.activateAccount, loading: _loading),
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
