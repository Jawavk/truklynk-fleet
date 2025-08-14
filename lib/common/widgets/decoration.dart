import 'package:flutter/material.dart';

import '../../pages/Home/presentation/constants/home_theme.dart';

class CustomDecorations {
  static BoxDecoration customBoxDecoration({
    Color color = HomeTheme.whiteColor,
    double borderRadius = 8.0,
    Color shadowColor = HomeTheme.blackColor,
    double blurRadius = 5.0,
    double spreadRadius = 1.0,
    Offset offset = const Offset(0, 2),
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: shadowColor,
          blurRadius: blurRadius,
          spreadRadius: spreadRadius,
          offset: Offset(0, 2),
        ),
      ],
    );
  }
}
