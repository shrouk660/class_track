import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/widget/error_banner.dart';
import 'package:class_track/ui/create_class/widget/create_class_field.dart';
import 'package:class_track/ui/create_class/widget/join_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../auth/widget/loading_child.dart';
import '../../auth/widget/validators.dart';
import '../../home/teacher/widget/teacher_card.dart';

class CreateClassForm extends StatefulWidget {
  const CreateClassForm({
    super.key,
    required this.joinCode,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onRegenerate,
    required this.onSubmit,
  });

  final String joinCode;
  final bool isSubmitting;
  final String? errorMessage;
  final VoidCallback onRegenerate;
  final void Function(String name, String semester) onSubmit;

  @override
  State<CreateClassForm> createState() => _CreateClassFormState();
}

class _CreateClassFormState extends State<CreateClassForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _semesterController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(_nameController.text, _semesterController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TeacherCard(
                    child: Column(
                      children: [
                        CreateClassField(
                          label: StringsManager.className,
                          controller: _nameController,
                          validator: Validators.required,
                        ),
                        SizedBox(height: 16.h),
                        CreateClassField(
                          label: StringsManager.semester,
                          controller: _semesterController,
                          validator: Validators.required,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  JoinCodeCard(
                    joinCode: widget.joinCode,
                    onRegenerate: widget.onRegenerate,
                  ),
                  if (widget.errorMessage != null) ...[
                    SizedBox(height: 12.h),
                    ErrorBanner(message: widget.errorMessage!),
                  ],
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: widget.isSubmitting ? null : _submit,
                child: ButtonChild(
                  text: StringsManager.createClass,
                  loading: widget.isSubmitting,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}