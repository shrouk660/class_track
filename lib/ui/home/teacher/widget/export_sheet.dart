import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/repository_scope.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/export_report_model.dart';
import 'package:class_track/ui/home/teacher/view_model/export_cubit.dart';
import 'package:class_track/ui/home/teacher/view_model/export_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../class_details/widget/class_details_segmented.dart';
import '../../../class_details/widget/teacher_error_view.dart';

class ExportSheet extends StatefulWidget {
  const ExportSheet({super.key, required this.classModel});

  final ClassModel classModel;

  @override
  State<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<ExportSheet> {
  ExportCubit? _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cubit != null) return;
    final scope = RepositoryScope.of(context);
    _cubit = ExportCubit(
      ExportSheetArgs(classModel: widget.classModel),
      scope.sessions,
      scope.attendance,
      scope.classes,
    )..load();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExportCubit>.value(
      value: _cubit!,
      child: BlocBuilder<ExportCubit, ExportState>(
        builder: (context, state) {
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      margin: EdgeInsets.only(bottom: 12.h),
                      decoration: BoxDecoration(
                        color: ColorsManager.Line,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  switch (state) {
                    ExportLoading() => Padding(
                      padding: EdgeInsets.symmetric(vertical: 36.h),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    ExportError(:final message) => TeacherErrorView(
                      message: message,
                      onRetry: () => _cubit?.load(),
                    ),
                    ExportReady() => _body(context, state),
                  },
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, ExportReady state) {
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<ExportCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          StringsManager.exportReport,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: ColorsManager.Ink,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          '${state.classModel.name} · ${state.classModel.semester}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            fontSize: 12.sp,
            color: ColorsManager.Muted,
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            Expanded(
              child: _FormatOption(
                selected: state.format == ExportFormat.csv,
                icon: Icons.grid_on_rounded,
                title: StringsManager.exportCsv,
                subtitle: StringsManager.exportCsvSub,
                onTap: () => cubit.selectFormat(ExportFormat.csv),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _FormatOption(
                selected: state.format == ExportFormat.pdf,
                icon: Icons.picture_as_pdf_outlined,
                title: StringsManager.exportPdf,
                subtitle: StringsManager.exportPdfSub,
                onTap: () => cubit.selectFormat(ExportFormat.pdf),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Text(
          StringsManager.exportRange,
          style: textTheme.titleSmall?.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Ink,
          ),
        ),
        SizedBox(height: 8.h),
        ClassDetailsSegmented(
          index: state.range.index,
          labels: [
            StringsManager.rangeLastSession,
            StringsManager.rangeThisMonth,
            StringsManager.semester,
          ],
          onChanged: (index) =>
              cubit.selectRange(ExportRange.values[index]),
        ),
        SizedBox(height: 16.h),
        Text(
          StringsManager.includeColumns,
          style: textTheme.titleSmall?.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Ink,
          ),
        ),
        SizedBox(height: 2.h),
        _ColumnSwitch(
          label: StringsManager.colStudentNameId,
          value: state.includeName,
          onChanged: (value) => cubit.setColumns(name: value),
        ),
        _ColumnSwitch(
          label: StringsManager.colDistance,
          value: state.includeDistance,
          onChanged: (value) => cubit.setColumns(distance: value),
        ),
        _ColumnSwitch(
          label: StringsManager.colQuizScore,
          value: state.includeScore,
          onChanged: (value) => cubit.setColumns(score: value),
        ),
        _ColumnSwitch(
          label: StringsManager.colMockFlag,
          value: state.includeMock,
          onChanged: (value) => cubit.setColumns(mock: value),
        ),
        if (state.error != null) ...[
          SizedBox(height: 6.h),
          Text(
            state.error!,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.Warning,
            ),
          ),
        ],
        SizedBox(height: 12.h),
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: state.isExporting ? null : cubit.export,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsManager.primaryColor,
              foregroundColor: ColorsManager.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            child: state.isExporting
                ? SizedBox(
              width: 20.r,
              height: 20.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: ColorsManager.white,
              ),
            )
                : Text(
              state.format == ExportFormat.csv
                  ? StringsManager.exportCsv
                  : StringsManager.exportPdf,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class _FormatOption extends StatelessWidget {
  const _FormatOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? ColorsManager.infoChipBg : ColorsManager.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selected ? ColorsManager.primaryColor : ColorsManager.Line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20.r,
              color:
              selected ? ColorsManager.primaryColor : ColorsManager.Muted,
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.Ink,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.sp,
                color: ColorsManager.Muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _ColumnSwitch extends StatelessWidget {
  const _ColumnSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: ColorsManager.Ink,
            ),
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}