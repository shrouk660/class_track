import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../class_details/widget/teacher_circle_button.dart';
import '../../class_details/widget/teacher_error_view.dart';
import '../view_model/quiz_builder_cubit.dart';
import '../view_model/quiz_builder_state.dart';
import '../widget/quiz_builder_content.dart';

class QuizBuilderScreen extends StatelessWidget {
  const QuizBuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cubit = context.read<QuizBuilderCubit>();
    return BlocListener<QuizBuilderCubit, QuizBuilderState>(
      listener: (context, state) {
        if (state is! QuizBuilderSaved) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(StringsManager.quizSaved)),
          );
        Navigator.of(context).pop(true);
      },
      child: Scaffold(
        backgroundColor: ColorsManager.teacherBackground,
        appBar: AppBar(
          backgroundColor: ColorsManager.teacherBackground,
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: Text(
            StringsManager.quizQuestions,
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
        body: BlocBuilder<QuizBuilderCubit, QuizBuilderState>(
          builder: (context, state) {
            if (state is QuizBuilderLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is QuizBuilderError) {
              return TeacherErrorView(
                message: state.message,
                onRetry: () => cubit.load(),
              );
            }
            if (state is QuizBuilderEditing) {
              return QuizBuilderContent(state: state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}