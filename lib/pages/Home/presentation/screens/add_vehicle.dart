import 'package:flutter/material.dart';

import '../../../../common/models/header_model.dart';
import '../../../../common/widgets/card.dart';
import '../../../../common/widgets/custom_list_tile.dart';
import '../../../../common/widgets/text_widget.dart';
import '../constants/home_theme.dart';

class AddVehicle extends StatefulWidget {
  const AddVehicle({super.key});

  @override
  State<AddVehicle> createState() => _AddVehicleState();
}

class _AddVehicleState extends State<AddVehicle> {
  String selectedValue = '';

  final List<Map<String, String>> vehicleList = [
    {
      "id": "DN",
      "name": "E.G MH1000",
      "capacity": "E.g.5 Tone",
      "location": "Mumbai",
      "status": "Active"
    },
    {
      "id": "TX",
      "name": "E.G TX200",
      "capacity": "E.g.10 Tone",
      "location": "Delhi",
      "status": "Inactive"
    },
    {
      "id": "KL",
      "name": "E.G KL300",
      "capacity": "E.g.7 Tone",
      "location": "Chennai",
      "status": "Active"
    },
    {
      "id": "DN",
      "name": "E.G MH1000",
      "capacity": "E.g.5 Tone",
      "location": "Mumbai",
      "status": "Active"
    },
    {
      "id": "TX",
      "name": "E.G TX200",
      "capacity": "E.g.10 Tone",
      "location": "Delhi",
      "status": "Inactive"
    },
    {
      "id": "KL",
      "name": "E.G KL300",
      "capacity": "E.g.7 Tone",
      "location": "Chennai",
      "status": "Active"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/headerlogo.png',
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.0,vertical: 8.0),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade900,
                          borderRadius: BorderRadius.all(Radius.circular(20)
                          ),
                        ),
                        child: AppText(text: "HJK55226", fontSize: 12),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  CustomListTile(
                    leading: HeaderItem(
                        isExpanded: true,
                        widget: Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.white),
                              borderRadius: BorderRadius.all(Radius.circular(30))),
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade800,
                                        borderRadius:
                                        BorderRadius.all(Radius.circular(30))),
                                    child: Row(
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(right: 8.0),
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(50))),
                                        ),
                                        Expanded(
                                            child: AppText(
                                              text: "Active 5",
                                              fontSize: 12,
                                            )),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade800,
                                        borderRadius:
                                        BorderRadius.all(Radius.circular(30))),
                                    child: Row(
                                      children: [
                                        Container(
                                          margin: EdgeInsets.only(right: 8.0),
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                              color: Colors.grey,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(50))),
                                        ),
                                        Expanded(
                                            child: AppText(
                                              text: "InActive 5",
                                              fontSize: 12,
                                            )),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                    title: HeaderItem(
                        isExpanded: false,
                        widget: SizedBox(
                          width: 10,
                        )),
                    trailing: HeaderItem(
                        isExpanded: false,
                        widget: Container(
                          height: 60,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.white),
                              borderRadius: BorderRadius.all(Radius.circular(30))),
                          child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Container(
                                padding: EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(30))),
                                child: Row(
                                  children: [
                                    AppText(
                                      text: "All trucks",
                                      fontSize: 12,
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(left: 12.0),
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(50))),
                                    )
                                  ],
                                ),
                              )),
                        )),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: vehicleList.length,
                      padding: EdgeInsets.only(bottom: 100),
                      itemBuilder: (context, index) {
                        final vehicle = vehicleList[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: CustomCard(
                            color: Colors.grey.shade900,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                children: [
                                  CustomListTile(
                                    leading: HeaderItem(
                                      widget: Stack(
                                        children: [
                                          Container(
                                            height: 80,
                                            width: 100,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade800,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Align(
                                              child: AppText(
                                                text: vehicle["id"] ?? "",
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: vehicle["status"] == "Active"
                                                    ? Colors.green
                                                    : Colors.red,
                                                borderRadius: BorderRadius.circular(50),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                      isExpanded: false,
                                    ),
                                    title: HeaderItem(
                                      isExpanded: true,
                                      widget: Container(
                                        margin: const EdgeInsets.only(left: 10),
                                        height: 80,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            AppText(
                                              text: "Select vehicle",
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(height: 2),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 4.0),
                                              decoration: BoxDecoration(
                                                color: Colors.yellow.shade700,
                                                border: Border.all(color: Colors.grey),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: AppText(
                                                text: vehicle["name"] ?? "",
                                                fontSize: 12,
                                                color: HomeTheme.blackColor,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  AppText(
                                                    text: vehicle["capacity"] ?? "",
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 20),
                                                  AppText(
                                                    text: vehicle["capacity"] ?? "",
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                  ),
                                                ],
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Location: ${vehicle["location"]}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            decoration: TextDecoration.underline,
                                            color: Colors.white,
                                            decorationColor: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        Text(
                                          "Status - ${vehicle["status"]}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            decoration: TextDecoration.underline,
                                            color: Colors.white,
                                            decorationColor: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.transparent,
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: HomeTheme.blackColor,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    '+ Add New Vehicles',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
