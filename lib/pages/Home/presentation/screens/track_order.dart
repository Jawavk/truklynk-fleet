import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/home_bloc.dart';
import '../../bloc/home_event.dart';
import '../../bloc/home_state.dart';
import '../constants/home_theme.dart';

class TrackOrder extends StatefulWidget {
  const TrackOrder({super.key});

  @override
  State<TrackOrder> createState() => _TrackOrderState();
}

class _TrackOrderState extends State<TrackOrder> {
  HomeBloc homeBloc = HomeBloc();
  bool showErrorDetails = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => homeBloc,
        child: BlocConsumer<HomeBloc, HomeState>(listener: (context, state) {
          if (state is HomeButtonSelected) {
            showErrorDetails = state.showErrorDetails;
          }
        }, builder: (context, state) {
          return SafeArea(
              child: Scaffold(
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                                Icons.arrow_back,color: HomeTheme.whiteColor,), // iOS-style back icon
                            onPressed: () {
                              Navigator.of(context)
                                  .pop(); // Pop the current route
                            },
                          ),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Track Order',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: HomeTheme.whiteColor,
                                ),
                              ),
                              Text(
                                '#30528',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: HomeTheme.whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () {},
                        child: const Text(
                          "MORE",
                          style: TextStyle(
                            color: Colors.orange,
                            decoration: TextDecoration
                                .underline, // Optional for link-like effect
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Card(
                    color: HomeTheme.darkGrayBlue, // Change color if selected
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Container(
                                    // padding: const EdgeInsets.all(8.0),
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Color(0xFF1D2229),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Image.asset(
                                      'assets/images/profile.png',
                                    )),
                                const SizedBox(width: 12),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Driver Name',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: HomeTheme.whiteColor),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Age: 25',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: HomeTheme.whiteColor),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.star,
                                            color: HomeTheme.whiteColor, size: 20),
                                        SizedBox(width: 4),
                                        Text(
                                          '4.5',
                                          style: TextStyle(
                                              fontSize: 16,
                                              color: HomeTheme.whiteColor),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Total Size: 302',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: HomeTheme.whiteColor),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 50, // Width of the circle container
                            height: 50, // Height of the circle container
                            decoration: const BoxDecoration(
                              color: HomeTheme
                                  .blackColor, // Background color inside the circle
                              shape: BoxShape
                                  .circle, // Make the container circular
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/phone.png', // Path to your image
                                width:
                                    30, // Set the width of the image (smaller than the container width)
                                height:
                                    30, // Set the height of the image (smaller than the container height)
                                fit: BoxFit
                                    .contain, // Ensures the image is fully visible inside the container
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Delivery Items',
                            style: TextStyle(
                              color: HomeTheme.whiteColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'MH4026',
                                  style: TextStyle(
                                    color: HomeTheme.blackColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'BHARAT BENZ - 5 tones capacity',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 200, // Set a fixed height for the Stack
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              children: [
                                // Background Image
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                        8), // Match border radius
                                    child: Image.asset(
                                      'assets/images/Truck.png',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),

                                // Centered content
                                Positioned(
                                  bottom: 20,
                                  left: 10,
                                  right: 10,
                                  top: 10,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset('assets/images/apple.png',
                                              width: 24, height: 24),
                                          const SizedBox(width: 6),
                                          const Text(
                                            '250 Kg Vegetables',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Image.asset(
                                              'assets/images/vehicle.png',
                                              width: 24,
                                              height: 24),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Vehicle Info',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Image.asset(
                                              'assets/images/vehicle.png',
                                              width: 24,
                                              height: 24),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Driver Info',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    color: Colors.grey[900],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HomeTheme.secondaryColor,
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'View map tracking',
                              style: TextStyle(color: HomeTheme.whiteColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text(
                            'Journey details',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: HomeTheme.whiteColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: ListView(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              // Timeline Item 1
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(width: 2),
                                              color: HomeTheme
                                                  .secondaryColor,
                                            ),
                                            child: ClipOval(
                                              child: Center(
                                                child: Image.asset(
                                                  'assets/images/truck_load.png',
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              width: 2,
                                              color: HomeTheme.secondaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Content Section
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Process statement 1',
                                                        style: TextStyle(
                                                          color: HomeTheme.whiteColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      Text(
                                                        'Process statement 1',
                                                        style: TextStyle(
                                                          color: HomeTheme.textGrey,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                      Icons.keyboard_arrow_down,
                                                      color: HomeTheme.whiteColor),
                                                  onPressed: () {
                                                    // Add your event handling logic here if needed
                                                  },
                                                ),
                                                const Text(
                                                  '5:56 am',
                                                  style: TextStyle(
                                                    color: HomeTheme.green,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Timeline Item 2
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(width: 2),
                                              color: HomeTheme.whiteColor,
                                            ),
                                            child: ClipOval(
                                              child: Center(
                                                child: Image.asset(
                                                  'assets/images/truck_load.png',
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              width: 2,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Content Section
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Process statement 2',
                                                        style: TextStyle(
                                                          color: HomeTheme.whiteColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      Text(
                                                        'Running 15 mins Late',
                                                        style: TextStyle(
                                                          color: HomeTheme.textGrey,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                      Icons.keyboard_arrow_down,
                                                      color: HomeTheme.whiteColor),
                                                  onPressed: () {
                                                    homeBloc.add(
                                                      ToggleErrorDropdownEvent(
                                                          showErrorDetails:
                                                              !showErrorDetails),
                                                    );
                                                  },
                                                ),
                                                const Text(
                                                  '10:49 am',
                                                  style: TextStyle(
                                                    color: HomeTheme.secondaryColor,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Timeline Item 3 with error
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(width: 2),
                                              color: HomeTheme.whiteColor,
                                            ),
                                            child: ClipOval(
                                              child: Center(
                                                child: Image.asset(
                                                  'assets/images/location.png',
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              width: 2,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Content Section
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Process statement 3',
                                                        style: TextStyle(
                                                          color: HomeTheme.whiteColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      Text(
                                                        'Running 15 mins Late',
                                                        style: TextStyle(
                                                          color: HomeTheme.textGrey,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: Icon(
                                                    !showErrorDetails
                                                        ? Icons
                                                            .keyboard_arrow_down
                                                        : Icons
                                                            .keyboard_arrow_up,
                                                    color: HomeTheme.whiteColor,
                                                  ),
                                                  onPressed: () {
                                                    homeBloc.add(
                                                      ToggleErrorDropdownEvent(
                                                          showErrorDetails:
                                                              !showErrorDetails),
                                                    );
                                                  },
                                                ),
                                                const SizedBox.shrink(),
                                              ],
                                            ),
                                            if (showErrorDetails)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(12),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[900],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'ERROR SUMMARY',
                                                        style: TextStyle(
                                                          color: Colors.grey,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4),
                                                      Text(
                                                        'Succeeded Title - On-time',
                                                        style: TextStyle(
                                                          color: HomeTheme.whiteColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4),
                                                      Text(
                                                        'Description: The deployment process failed.',
                                                        style: TextStyle(
                                                          color: HomeTheme.textGrey,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ));
        }));
  }
}
