import 'package:class_track/core/resources/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.r),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.maybePop(context),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ColorsManager.white,
            border: Border.all(color: ColorsManager.Line),
          ),
          child: Icon(Icons.chevron_left, size: 22.r),
        ),
      ),
    );
  }
}
