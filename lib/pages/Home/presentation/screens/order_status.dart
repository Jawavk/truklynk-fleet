
import 'package:flutter/material.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/text_widget.dart';

class OrderStatus extends StatefulWidget {
  const OrderStatus({super.key});

  @override
  State<OrderStatus> createState() => _OrderStatusState();
}

class _OrderStatusState extends State<OrderStatus> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
                child: Container(
                  color: Colors.amber,
                  child: Center(
                      child: Column(
                        children: [
                          TitleText(text: "Dropping Point"),
                          Button(
                              label: "label",
                              onPressed: () {
                                // BottomSheetComponent.show(context, onSave: () {});
                              })
                        ],
                      )),
                ))
          ],
        ),
      ),
    );
  }
}
