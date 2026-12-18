import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/firebase_attendance_repository.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/di/repository_scope.dart';
import '../view_model/punch_in_cubit.dart';
import '../view_model/punch_in_state.dart';
import '../widget/location_permission_view.dart';
import '../widget/mock_location_view.dart';
import '../widget/punch_in_content.dart';
import '../widget/session_closed_view.dart';

class PunchInScreen extends StatelessWidget {
  const PunchInScreen({super.key, required this.session});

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
          StringsManager.attendanceTitle,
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
      body: BlocProvider(
        create: (context) => PunchInCubit(
          session,
          RepositoryScope.of(context).attendance,
        ),
        child: BlocBuilder<PunchInCubit, PunchInState>(
          builder: (context, state) {
            final cubit = context.read<PunchInCubit>();
            return switch (state) {
              PunchInIdle() || PunchInLocating() => PunchInContent(
                session: session,
                isLocating: state is PunchInLocating,
                onPunchIn: () => cubit.punchIn(),
              ),
              PunchInPermissionDenied(:final permanent) => LocationPermissionView(
                permanent: permanent,
                onAllow: () => cubit.punchIn(),
                onOpenSettings: () => cubit.openSettings(),
                onBack: () => Navigator.of(context).pop(false),
              ),
              PunchInAccepted(:final distanceMeters) => PunchInResult(
                accepted: true,
                distanceMeters: distanceMeters,
                allowedMeters: session.radiusMeters,
              ),
              PunchInRejected(
                  :final distanceMeters,
                  :final reason,
                  :final mockDetected,
              ) =>
              mockDetected
                  ? MockLocationView(
                distanceMeters: distanceMeters,
                allowedMeters: session.radiusMeters,
                onBack: () => Navigator.of(context).pop(false),
              )
                  : PunchInResult(
                accepted: false,
                distanceMeters: distanceMeters,
                allowedMeters: session.radiusMeters,
                reason: reason,
              ),
              PunchInExpired() => SessionClosedView(
                onBack: () => Navigator.of(context).pop(false),
              ),
              PunchInAlreadyRecorded(:final record) =>
                  PunchInAlreadyRecordedView(
                    record: record,
                    allowedMeters: session.radiusMeters,
                  ),
              PunchInWeakSignal(:final accuracyMeters, :final radiusMeters) =>
                  PunchInWeakSignalView(
                    accuracyMeters: accuracyMeters,
                    radiusMeters: radiusMeters,
                    onRetry: () => cubit.punchIn(),
                    onBack: () => Navigator.of(context).pop(false),
                  ),
              PunchInFailed(:final message) => PunchInResult(failed: message),
            };
          },
        ),
      ),
    );
  }
}