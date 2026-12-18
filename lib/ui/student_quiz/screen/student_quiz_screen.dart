import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/firebase_attendance_repository.dart';
import 'package:class_track/data/repositories/firebase_quiz_repository.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/student_quiz/view_model/student_quiz_cubit.dart';
import 'package:class_track/ui/student_quiz/view_model/student_quiz_state.dart';
import 'package:class_track/ui/student_quiz/widget/student_quiz_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/repository_scope.dart';

class StudentQuizScreen extends StatelessWidget {
  const StudentQuizScreen({super.key, required this.session});

  final SessionStatusModel session;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      backgroundColor: ColorsManager.BackgroundColor,
      appBar: AppBar(
        backgroundColor: ColorsManager.BackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          StringsManager.attendanceQuiz,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Ink,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward : Icons.arrow_back,
            color: ColorsManager.Ink,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocProvider(
        create: (context) => StudentQuizCubit(
          session,
          RepositoryScope.of(context).quiz,
          RepositoryScope.of(context).attendance,
        )..load(),
        child: BlocBuilder<StudentQuizCubit, StudentQuizState>(
          builder: (context, state) {
            return switch (state) {
              StudentQuizLoading() =>
              const Center(child: CircularProgressIndicator()),
              StudentQuizError(:final message) => Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              StudentQuizSubmitted(:final score, :final total) =>
                  StudentQuizResult(score: score, total: total),
              StudentQuizReady() => StudentQuizContent(
                state: state,
                onSelectAnswer: (question, option) => context
                    .read<StudentQuizCubit>()
                    .selectAnswer(question, option),
                onGoTo: (index) =>
                    context.read<StudentQuizCubit>().goTo(index),
                onSubmit: () => context.read<StudentQuizCubit>().submit(),
              ),
            };
          },
        ),
      ),
    );
  }
}