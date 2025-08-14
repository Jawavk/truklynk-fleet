import 'package:flutter/material.dart';

import 'decoration.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final Color color;
  // final double elevation;


  CustomCard({
    required this.child,
    this.color = Colors.white,
    // this.elevation =0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius:BorderRadius.all(Radius.circular(20.0)),
        // shadowColor: Colors.black.withOpacity(0.5),
        // blurRadius: elevation,
        // offset: Offset(0, 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }
}
