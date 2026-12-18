import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/join_class/view_model/join_class_cubit.dart';
import 'package:class_track/ui/join_class/view_model/join_class_state.dart';
import 'package:class_track/ui/join_class/widget/join_class_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class JoinClassScreen extends StatelessWidget {
  const JoinClassScreen({super.key});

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
          StringsManager.joinClass,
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
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      body: BlocConsumer<JoinClassCubit, JoinClassState>(
        listener: (context, state) {
          if (state is JoinClassJoined) {
            // true tells Home to reload, so the class shows up right away.
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          return switch (state) {
            JoinClassEditing() => JoinClassContent(
              state: state,
              onCodeChanged: (value) =>
                  context.read<JoinClassCubit>().onCodeChanged(value),
              onLookUp: () => context.read<JoinClassCubit>().lookUp(),
              onJoin: () => context.read<JoinClassCubit>().join(),
            ),
            JoinClassJoined() => const Center(
              child: CircularProgressIndicator(),
            ),
          };
        },
      ),
    );
  }
}