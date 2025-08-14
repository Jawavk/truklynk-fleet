import 'package:flutter/material.dart';

class HomeTheme {
  static const Color primaryColor = Color(0xFF2C2C2E);
  static const Color secondaryColor = Color(0xFFBB1E29);
  static const Color whiteColor = Colors.white;
  static const Color blackColor = Colors.black;
  static const Color ashColor = Color(0xFF909090);
  static const Color blueColor = Color(0xFF1E3A8A);
  static const Color cardBackgroundColor = Color(0xFF090E14);
  static const Color textGrey = Color(0xFFB8BEC7);
  static const Color green = Color(0xFF006400);
  static const Color lightblack = Color(0xFF555555);
  static const Color lightblue = Color(0xFFADD8E6);
  static const Color darkGrayBlue = Color(0xFF3E434B); // #3E434B color
  static const Color darkBlueGray = Color(0xFF090E14); // #090E14 color
  static const LinearGradient combinedGradient = LinearGradient(
    colors: [
      Color(0xFF3E434B), // Dark Gray Blue
      Color(0xFF090E14), // Dark Blue Gray
    ],
    begin: Alignment.topLeft, // Start from top left
    end: Alignment.bottomRight, // End at bottom right
  );
}
