import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/class_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HistoryClassSelector extends StatelessWidget {
  const HistoryClassSelector({
    super.key,
    required this.classes,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<ClassModel> classes;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  bool get _hasChoice => classes.length > 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final selected =
    (selectedIndex >= 0 && selectedIndex < classes.length)
        ? classes[selectedIndex]
        : null;
    return GestureDetector(
      onTap: _hasChoice ? () => _openSheet(context) : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ColorsManager.Line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selected?.name ?? StringsManager.classLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorsManager.Ink,
                ),
              ),
            ),
            if (_hasChoice)
              Icon(
                isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                size: 22.r,
                color: ColorsManager.Muted,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: ColorsManager.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: Text(
                  StringsManager.classLabel,
                  style:
                  Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Ink,
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: classes.length,
                  itemBuilder: (itemContext, index) {
                    final classModel = classes[index];
                    return ListTile(
                      title: Text(
                        classModel.name,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorsManager.Ink,
                        ),
                      ),
                      subtitle: Text(
                        classModel.semester,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ColorsManager.Muted,
                        ),
                      ),
                      trailing: index == selectedIndex
                          ? Icon(
                        Icons.check_rounded,
                        size: 20.r,
                        color: ColorsManager.primaryColor,
                      )
                          : null,
                      onTap: () => Navigator.of(itemContext).pop(index),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (picked != null) onChanged(picked);
  }
}