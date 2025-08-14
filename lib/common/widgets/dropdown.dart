import 'package:flutter/material.dart';

import '../../pages/Home/presentation/constants/home_theme.dart';


class CustomDropdownMenu extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final double width;

  CustomDropdownMenu({
    required this.value,
    required this.items,
    required this.onChanged,
    this.width = 150
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DropdownButton<String>(
        value: value.isEmpty ? null : value,
        items: items.map<DropdownMenuItem<String>>((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        isExpanded: true,
        underline: Container(
          height: 2,
          color: HomeTheme.whiteColor,
        ),
      ),
    );
  }
}
