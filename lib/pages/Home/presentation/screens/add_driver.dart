import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/home_bloc.dart';
import '../../bloc/home_event.dart';
import '../../bloc/home_state.dart';
import '../constants/home_theme.dart';

class AddDriver extends StatefulWidget {
  const AddDriver({super.key});

  @override
  State<AddDriver> createState() => _AddDriverState();
}

class _AddDriverState extends State<AddDriver> {
  HomeBloc homeBloc = HomeBloc();
  TextEditingController _searchController = TextEditingController();
  String selectedButton = '';
  int? _selectedValue;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) => homeBloc,
        child: BlocConsumer<HomeBloc, HomeState>(listener: (context, state) {
          if (state is HomeButtonSelectedState) {
            selectedButton = state.selectedButton;
          }
          if (state is HomeDriverSelectionState) {
            print('Driver selected: ${state.selectedDriverIndex}');
          }
        }, builder: (context, state) {
          return SafeArea(
              child: Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: AppBar(
              surfaceTintColor: Colors.black,
              backgroundColor: Colors.black,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back), // iOS-style back icon
                onPressed: () {
                  Navigator.of(context).pop(); // Pop the current route
                },
              ),
              title: const Text(
                'Assign Driver',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
            ),
            body: Column(
              children: [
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
                        print('Search text: $text');
                      },
                    ),
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Column(
                    children: [
                      SingleChildScrollView(
                        scrollDirection:
                            Axis.horizontal, // Allow horizontal scrolling
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment
                              .start, // Align buttons to the start
                          children: [
                            // First button: "Age 19-25"
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0), // Add horizontal spacing
                              child: OutlinedButton(
                                onPressed: () {
                                  homeBloc.add(SelectButtonEvent(
                                      selectedButton: 'Age 19-25'));
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: selectedButton == 'Age 19-25'
                                        ? HomeTheme.lightblack
                                        : Colors.white,
                                  ),
                                  backgroundColor: selectedButton == 'Age 19-25'
                                      ? HomeTheme.lightblack
                                      : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        8.0), // Rounded corners
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          8.0), // Adjust padding to make button smaller
                                  minimumSize: const Size(80,
                                      30), // Reduce width size (default min width is 88)
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize
                                      .min, // Shrink wrap the Row to the content size
                                  children: [
                                    if (selectedButton == 'Age 19-25') ...[
                                      const CircleAvatar(
                                        radius: 5,
                                        backgroundColor: Colors.green,
                                      ),
                                    ],
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Age 19-25',
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.arrow_drop_down,
                                        color: selectedButton == 'Age 19-25'
                                            ? Colors.green
                                            : Colors.white,
                                      ),
                                      onPressed: () {},
                                      padding: EdgeInsets
                                          .zero, // Remove extra padding around the icon
                                      constraints: const BoxConstraints(
                                          minWidth: 0,
                                          minHeight:
                                              0), // Remove minimum width/height for the icon
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Second button: "Available since 5 days"
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0), // Add horizontal spacing
                              child: OutlinedButton(
                                onPressed: () {
                                  homeBloc.add(SelectButtonEvent(
                                      selectedButton:
                                          'Available since 5 days'));
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: selectedButton ==
                                            'Available since 5 days'
                                        ? HomeTheme.lightblack
                                        : Colors.white,
                                  ),
                                  backgroundColor:
                                      selectedButton == 'Available since 5 days'
                                          ? HomeTheme.lightblack
                                          : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0), // Adjust padding
                                  minimumSize:
                                      const Size(80, 30), // Set a smaller width
                                ),
                                child: Row(
                                  mainAxisSize:
                                      MainAxisSize.min, // Shrink wrap the Row
                                  children: [
                                    if (selectedButton ==
                                        'Available since 5 days') ...[
                                      const CircleAvatar(
                                        radius: 5,
                                        backgroundColor: Colors.green,
                                      ),
                                    ],
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Available since 5 days',
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.arrow_drop_down,
                                        color: selectedButton ==
                                                'Available since 5 days'
                                            ? Colors.green
                                            : Colors.white,
                                      ),
                                      onPressed: () {},
                                      padding: EdgeInsets
                                          .zero, // Remove extra padding
                                      constraints: const BoxConstraints(
                                          minWidth: 0,
                                          minHeight: 0), // Remove constraints
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Third button: "4.5"
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0), // Add horizontal spacing
                              child: OutlinedButton(
                                onPressed: () {
                                  homeBloc.add(
                                      SelectButtonEvent(selectedButton: '4.5'));
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: selectedButton == '4.5'
                                        ? HomeTheme.lightblack
                                        : Colors.white,
                                  ),
                                  backgroundColor: selectedButton == '4.5'
                                      ? HomeTheme.lightblack
                                      : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          8.0), // Adjust padding to reduce width
                                  minimumSize:
                                      Size(80, 30), // Adjust width size
                                ),
                                child: Row(
                                  mainAxisSize:
                                      MainAxisSize.min, // Shrink wrap the Row
                                  children: [
                                    if (selectedButton == '4.5') ...[
                                      const CircleAvatar(
                                        radius: 5,
                                        backgroundColor: Colors.green,
                                      ),
                                    ],
                                    const SizedBox(width: 4),
                                    Text(
                                      '4.5', // Display selected value
                                      style: TextStyle(
                                        color: selectedButton == '4.5'
                                            ? Colors.green
                                            : Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.arrow_drop_down,
                                        color: selectedButton == '4.5'
                                            ? Colors.green
                                            : Colors.white,
                                      ),
                                      onPressed: () {},
                                      padding: EdgeInsets
                                          .zero, // Remove extra padding
                                      constraints: const BoxConstraints(
                                          minWidth: 0,
                                          minHeight: 0), // Remove constraints
                                    ),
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
                const SizedBox(
                  height: 8,
                ),
                Expanded(
                  child: BlocBuilder<HomeBloc, HomeState>(
                    builder: (context, state) {
                      final homeBloc = context.read<HomeBloc>();
                      return ListView.builder(
                        itemCount: 8,
                        itemBuilder: (context, index) {
                          final isSelected =
                              state is HomeDriverSelectionState &&
                                  state.selectedDriverIndex == index;

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Card(
                              color: isSelected
                                  ? HomeTheme.lightblue.withOpacity(0.2)
                                  : Colors.black, // Change color if selected
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                    color: Colors.grey.withOpacity(0.3)),
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(20)),
                              ),
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8.0),
                                            decoration: BoxDecoration(
                                              color: Colors.grey,
                                              borderRadius:
                                                  BorderRadius.circular(12),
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
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          HomeTheme.whiteColor,
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Age: 25',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color:
                                                          HomeTheme.whiteColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Icon(Icons.star,
                                                      color: Colors.white,
                                                      size: 20),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    '4.5',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        color: HomeTheme
                                                            .whiteColor),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Total Size: 302',
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        color: HomeTheme
                                                            .whiteColor),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Radio<int>(
                                      value: index,
                                      groupValue: state
                                              is HomeDriverSelectionState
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
                      );
                    },
                  ),
                ),
                _buildAddButton(context)
              ],
            ),
          ));
        }));
  }

  Widget _buildAddButton(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final bool isButtonEnabled = state is HomeDriverSelectionState &&
            state.selectedDriverIndex != -1;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: HomeTheme.blackColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isButtonEnabled
                      ? () {
                          Navigator.pushNamed(context, '/AssignDriver');
                        }
                      : null, // Disable button when not enabled
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isButtonEnabled
                        ? HomeTheme.secondaryColor
                        : HomeTheme.lightblack,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Next',
                    style: TextStyle(
                      color: HomeTheme.whiteColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
            ],
          ),
        );
      },
    );
  }
}
