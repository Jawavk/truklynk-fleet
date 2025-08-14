import 'package:flutter/material.dart';

import 'app_colors.dart';

class Button extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color backgroundColor;
  final double height;

  const Button({
    super.key,
    this.height = 40,
    this.backgroundColor = AppColors.white,
    required this.label,
    required this.onPressed,
    this.color = AppColors.black,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      // width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: backgroundColor,
          padding: const EdgeInsets.all(8.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
