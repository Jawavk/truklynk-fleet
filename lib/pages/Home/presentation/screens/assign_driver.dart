import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/config.dart';
import '../../../../services/api_service.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/home_event.dart';
import '../../bloc/home_state.dart';
import '../../data/repository/home_repo.dart';
import '../constants/home_theme.dart';

class AssignDriver extends StatefulWidget {
  const AssignDriver({super.key});

  @override
  State<AssignDriver> createState() => _AssignDriverState();
}

class _AssignDriverState extends State<AssignDriver> {
  late final HomeBloc homeBloc = _createHomeBloc();
  TextEditingController _searchController = TextEditingController();
  int? _selectValue;

  HomeBloc _createHomeBloc() {
    final apiService = ApiService(
      URL: AppConfig.URL,
      HOST: AppConfig.HOST,
      API_PREFIX: AppConfig.API_PREFIX,
    );

    // Initialize ProfileRepo
    final homeRepo = HomeRepo();

    // Initialize ProfileBloc with ProfileRepo
    return HomeBloc();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => homeBloc,
        child: BlocConsumer<HomeBloc, HomeState>(listener: (context, state) {
          if (state is HomeDriverSelectionState) {
            print('Driver selected: ${state.selectedDriverIndex}');
          }
        }, builder: (context, state) {
          return SafeArea(
              child: Scaffold(
                  body: Column(
            children: [
              Container(
                height: 200, // Set the height for the container
                decoration: const BoxDecoration(
                  color: HomeTheme.lightblack, // Set the background color
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(34),
                    bottomRight: Radius.circular(34),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                              Icons.arrow_back), // iOS-style back icon
                          onPressed: () {
                            Navigator.of(context)
                                .pop(); // Pop the current route
                          },
                        ),
                        const Text(
                          'Assign Driver',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: HomeTheme.whiteColor,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Card(
                        color:
                            HomeTheme.darkGrayBlue, // Change color if selected
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(20)),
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
                                      padding: const EdgeInsets.all(8.0),
                                      decoration: BoxDecoration(
                                        color: Colors.grey,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'DN',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                                color: Colors.white, size: 20),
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
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(
                                    Icons.keyboard_arrow_down_outlined),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                "Total Trips",
                                style: TextStyle(
                                    fontSize: 14, color: HomeTheme.ashColor),
                              ),
                              Text(
                                "302",
                                style: TextStyle(
                                    fontSize: 14, color: HomeTheme.whiteColor),
                              )
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                "Available Since",
                                style: TextStyle(
                                    fontSize: 14, color: HomeTheme.ashColor),
                              ),
                              Text(
                                "Last 2 days",
                                style: TextStyle(
                                    fontSize: 14, color: HomeTheme.whiteColor),
                              )
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Container(
                  width: 400,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search Driver',
                      suffixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    style: const TextStyle(
                        color: HomeTheme.whiteColor
                    ),
                    onChanged: (text) {
                      // Handle search text change
                      print('Search text: $text');
                    },
                  ),
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    Color primaryColor = HomeTheme.lightblue;
                    final isSelected = state is HomeDriverSelectionState &&
                        state.selectedDriverIndex == index;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Card(
                        color: isSelected
                            ? primaryColor.withOpacity(0.2)
                            : Colors.black,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(20)),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.all(6.0),
                                      child: Image.asset(
                                        'assets/images/truck-right.png',
                                        width: 40,
                                        height: 40,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Flexible(
                                                child: Text(
                                                  'BHARAT BENZ',
                                                  style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          HomeTheme.whiteColor),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8.0,
                                                        vertical: 4.0),
                                                decoration: BoxDecoration(
                                                  color: HomeTheme.blueColor,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Text(
                                                  'MH4026',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Image.asset(
                                                  'assets/images/dive.png',
                                                  width: 20,
                                                  height: 20),
                                              const SizedBox(width: 4),
                                              const Flexible(
                                                child: Text(
                                                  '12 Tons',
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color:
                                                          HomeTheme.whiteColor),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Flexible(
                                                child: Text(
                                                  '25000Km',
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color:
                                                          HomeTheme.whiteColor),
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                              Radio<int>(
                                value: index,
                                groupValue: state is HomeDriverSelectionState
                                    ? state.selectedDriverIndex
                                    : -1, // Default to -1 if no driver is selected
                                onChanged: (int? value) {
                                  if (value != null) {
                                    homeBloc.add(SelectDriverEvent(
                                        selectedDriverIndex: value));
                                  }
                                },
                                activeColor: HomeTheme.whiteColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              _buildAssignButton(context)
            ],
          )));
        }));
  }

  Widget _buildAssignButton(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(builder: (context, state) {
      final bool isButtonEnabled =
          state is HomeDriverSelectionState && state.selectedDriverIndex != -1;
      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: HomeTheme.blackColor,
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (isButtonEnabled) {
                    Navigator.pushNamed(context, '/TrackOrder');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select a driver first.')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isButtonEnabled
                      ? HomeTheme.secondaryColor
                      : HomeTheme.lightblack,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Assign',
                  style: TextStyle(
                      color: HomeTheme.whiteColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
          ]));
    });
  }
}
