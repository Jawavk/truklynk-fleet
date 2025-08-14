import 'package:flutter/material.dart';

class CheckpointTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isLast;
  final bool isEnabled;
  final ValueChanged<bool?>? onChanged;

  const CheckpointTile({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isLast,
    required this.onChanged,
    required this.isEnabled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted ? Colors.red : isEnabled? Colors.white: Colors.grey, // Grey border when disabled
                      width: isCompleted ? 4 : 2,
                    ),
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isEnabled || isCompleted ? Colors.white : Colors.grey[300],
                  ),
                ),
              ],
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 50,
                color: Colors.grey,
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isEnabled ? Colors.white : Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: isEnabled ? Colors.grey : Colors.grey[400],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Checkbox(
          value: isCompleted,
          onChanged: onChanged,
          activeColor: isCompleted
              ? Colors.red
              : isEnabled
              ? Colors.white
              : Colors.grey, // Dynamic activeColor
          checkColor: Colors.white,
        ),
      ],
    );
  }
}
