import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ButtonChild extends StatelessWidget {
  const ButtonChild({super.key, required this.text, required this.loading});
  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (!loading) return Text(text);
    return SizedBox(
      width: 22.r,
      height: 22.r,
      child: const CircularProgressIndicator(
        strokeWidth: 2.5,
        color: Colors.white,
      ),
    );
  }
}
