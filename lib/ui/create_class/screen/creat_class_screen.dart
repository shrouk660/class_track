import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../class_details/widget/teacher_circle_button.dart';
import '../view_model/creat_class_state.dart';
import '../view_model/create_class_cubit.dart';
import '../widget/create_class_form.dart';

class CreateClassScreen extends StatelessWidget {
  const CreateClassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      backgroundColor: ColorsManager.teacherBackground,
      appBar: AppBar(
        backgroundColor: ColorsManager.teacherBackground,
        elevation: 0,
        centerTitle: true,
        title: Text(
          StringsManager.createClass,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Ink,
          ),
        ),
        leadingWidth: 56.w,
        leading: Padding(
          padding: EdgeInsetsDirectional.only(start: 16.w, top: 8.h, bottom: 8.h),
          child: TeacherCircleButton(
            icon: isRtl ? Icons.arrow_forward : Icons.arrow_back,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: BlocListener<CreateClassCubit, CreateClassState>(
        listenWhen: (previous, current) => current is CreateClassCreated,
        listener: (context, state) {
          if (state is CreateClassCreated) {
            Navigator.of(context).pop(true);
          }
        },
        child: BlocBuilder<CreateClassCubit, CreateClassState>(
          builder: (context, state) {
            return switch (state) {
              CreateClassEditing(
                  :final joinCode,
                  :final isSubmitting,
                  :final errorMessage,
              ) =>
                  CreateClassForm(
                    joinCode: joinCode,
                    isSubmitting: isSubmitting,
                    errorMessage: errorMessage,
                    onRegenerate: () =>
                        context.read<CreateClassCubit>().regenerateCode(),
                    onSubmit: (name, semester) =>
                        context.read<CreateClassCubit>().create(
                          name: name,
                          semester: semester,
                        ),
                  ),
              CreateClassCreated() => const Center(
                child: CircularProgressIndicator(),
              ),
            };
          },
        ),
      ),
    );
  }
}