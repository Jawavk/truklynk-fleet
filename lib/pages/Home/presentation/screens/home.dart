import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common/models/header_model.dart';
import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_colors.dart';
import '../../../../common/widgets/custom_list_tile.dart';
import '../../../../common/widgets/text_widget.dart';
import '../../../../services/token_service.dart';
import '../../../../utils/helper_functions.dart';
import '../../../Auth/data/models/auth_model.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/home_event.dart';
import '../../bloc/home_state.dart';
import '../../data/repository/home_repo.dart';
import '../constants/order_theme.dart';
import 'Profile/route_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedValue = '';
  TokenService tokenService = TokenService();
  Future<Createuser?>? _userFuture;
  int? vehicleSno;
  final HomeBloc _homeBloc = HomeBloc();
  Createuser? user;
  final HomeRepo homeRepo = HomeRepo();
  bool isTrackingActive = false;
  Timer? _checkStatusTimer;
  bool _isFetchingVehicleSno = false;
  bool _isInitialLoading = true;
  int _selectedTabIndex = 0; // Track selected tab

  @override
  void initState() {
    super.initState();
    _getCachedVehicleSno().then((cachedVehicleSno) {
      if (cachedVehicleSno != null) {
        print('cachedVehicleSno$cachedVehicleSno');
        setState(() {
          vehicleSno = cachedVehicleSno;
          _isInitialLoading = false;
        });
        _userFuture = _getUserDetails().then((fetchedUser) {
          user = fetchedUser;
          print('usersss${jsonEncode(user)}');
          if (fetchedUser?.serviceProviders != null && fetchedUser!.serviceProviders.isNotEmpty) {
            _homeBloc.add(FetchVehicleBookingsEvent(
              serviceProviderSno: fetchedUser.serviceProviders[0]['service_providers_sno'],
              vehicleSno: cachedVehicleSno,
              filterType: _selectedTabIndex, // Use selected tab for filtering
            ));
            _getCurrentLocation(cachedVehicleSno);
          }
          return fetchedUser;
        });
      } else {
        _userFuture = _getUserDetails().then((fetchedUser) {
          user = fetchedUser;
          if (fetchedUser?.vehicleCode != null && !_isFetchingVehicleSno) {
            _isFetchingVehicleSno = true;
            _homeBloc.add(FetchVehicleSnoEvent(vehicleId: fetchedUser!.vehicleCode!));
          }
          return fetchedUser;
        });
        _homeBloc.add(LoadDeliveryData());
      }
    });

    // Use Future.delayed to stagger the periodic timer
    _checkStatusTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      await Future.delayed(Duration(milliseconds: 300)); // Add a small delay
      _checkVehicleLinkStatus();
    });
  }

  @override
  void dispose() {
    _checkStatusTimer?.cancel();
    _homeBloc.close();
    super.dispose();
  }

  // Fetch user details and cache them
  Future<Createuser?> _getUserDetails() async {
    return await tokenService.getUser();
  }

  // Save vehicleSno to SharedPreferences
  Future<void> _saveVehicleSno(int? vehicleSno) async {
    final prefs = await SharedPreferences.getInstance();
    if (vehicleSno != null) {
      await prefs.setInt('vehicleSno', vehicleSno);
    } else {
      await prefs.remove('vehicleSno');
    }
  }

  // Get cached vehicleSno from SharedPreferences
  Future<int?> _getCachedVehicleSno() async {
    final prefs = await SharedPreferences.getInstance();
    print('hai${prefs.getInt('vehicleSno')}');
    return prefs.getInt('vehicleSno');
  }

  // Fetch current location and update via bloc
  Future<void> _getCurrentLocation(int vehicleSno) async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permissions are permanently denied');
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _homeBloc.add(UpdateVehicleLocationEvent(
        vehicleSno: vehicleSno,
        lat: position.latitude,
        lng: position.longitude,
      ));

      print('Location sent: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _checkVehicleLinkStatus() async {
    print('Background check:');

    // Skip if the widget is not mounted, BLoC is closed, or fetching is in progress
    if (!mounted || _homeBloc.isClosed || _isFetchingVehicleSno) return;

    try {
      // Fetch user details if not already available
      if (user == null) {
        user = await _getUserDetails();
      }

      // Check if vehicle code is available
      if (user?.vehicleCode != null) {
        // If vehicleSno is already set, skip fetching
        if (vehicleSno != null) {
          print('Vehicle details already up-to-date. Skipping fetch.');
          return;
        }

        // Proceed to fetch vehicleSno only if necessary
        print('Background check: Fetching vehicleSno for ${user!.vehicleCode}');
        _isFetchingVehicleSno = true;
        _homeBloc.add(FetchVehicleSnoEvent(vehicleId: user!.vehicleCode!));
      }
    } catch (e) {
      print("Error in vehicle link check: $e");
      _isFetchingVehicleSno = false;

      // Update initial loading state if needed
      if (_isInitialLoading) {
        setState(() {
          _isInitialLoading = false;
        });
      }
    }
  }

  Future<void> _toggleLocationTracking() async {
    if (vehicleSno == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle not found. Cannot start tracking.')),
      );
      return;
    }

    setState(() {
      isTrackingActive = !isTrackingActive;
    });

    if (isTrackingActive) {
      _homeBloc.add(StartLocationTrackingEvent(vehicleSno: vehicleSno));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location tracking started')),
      );
    } else {
      _homeBloc.add(StopLocationTrackingEvent());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location tracking stopped')),
      );
    }
  }

  Future<void> _viewLocationHistory() async {
    if (vehicleSno == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle not found. Cannot view history.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RouteDetails(vehicleSno: vehicleSno),
      ),
    );
  }

  // Build custom tab with conditional green dot indicator
  Widget _buildTab(String text, int index) {
    bool isSelected = _selectedTabIndex == index;
    return Tab(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected && index != 2) // Show green circle for Active/Inactive, not All Trucks
              Container(
                margin: EdgeInsets.only(right: 8.0),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
              ),
            if (!isSelected && index == 1) // Grey circle for Inactive when not selected
              Container(
                margin: EdgeInsets.only(right: 8.0),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
              ),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
                textAlign: isSelected ? TextAlign.left : TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected && index == 2) // Show one green circle for All Trucks
              Container(
                margin: EdgeInsets.only(left: 8.0),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Filter bookings based on selected tab
  List<dynamic> _filterBookings(List<dynamic> bookings, int tabIndex) {
    switch (tabIndex) {
      case 0: // Active
        return bookings.where((booking) => booking.bookingStatusCd != 78).toList();
      case 1: // Inactive
        return bookings.where((booking) => booking.bookingStatusCd == 78).toList();
      case 2: // All Trucks
      default:
        return bookings;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _homeBloc,
      child: SafeArea(
        child: Scaffold(
          body: BlocConsumer<HomeBloc, HomeState>(
            listener: (context, state) {
              print('Bloc state: $state');
              if (state is VehicleSnoFetchedState) {
                print('VehicleSnoFetchedState: vehicleSno = ${state.vehicleSno}');
                _isFetchingVehicleSno = false;
                setState(() {
                  _isInitialLoading = false;
                  vehicleSno = state.vehicleSno;
                });
                _saveVehicleSno(state.vehicleSno);

                if (state.vehicleSno != null &&
                    user?.serviceProviders != null &&
                    user!.serviceProviders.isNotEmpty) {
                  context.read<HomeBloc>().add(
                    FetchVehicleBookingsEvent(
                      serviceProviderSno: user?.serviceProviders[0]['service_providers_sno'],
                      vehicleSno: state.vehicleSno,
                      filterType: _selectedTabIndex, // Use selected tab for filtering
                    ),
                  );
                  _getCurrentLocation(state.vehicleSno!);
                }
              }
            },
            builder: (context, state) {
              print('BlocBuilder state: $state, isInitialLoading: $_isInitialLoading');
              if (_isInitialLoading || state is HomeInitial) {
                return Center(child: CircularProgressIndicator());
              }

              if (state is VehicleSnoFetchedState && state.vehicleSno == null) {
                return Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '🧳',
                        style: TextStyle(fontSize: 100),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No Vehicle Found',
                        style: TextStyle(
                          color: OrderTheme.whiteColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '🤔 Looks like you have no Vehicle at this moment.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset('assets/images/headerlogo.png'),
                        FutureBuilder<Createuser?>(
                          future: _userFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return CircularProgressIndicator();
                            } else if (snapshot.hasError) {
                              return AppText(text: "Error", fontSize: 12);
                            } else if (snapshot.hasData) {
                              return Container(
                                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade900,
                                  borderRadius: BorderRadius.all(Radius.circular(20)),
                                ),
                                child: AppText(
                                  text: snapshot.data?.vehicleCode ?? "No Code",
                                  fontSize: 12,
                                ),
                              );
                            } else {
                              return AppText(text: "No Code", fontSize: 12);
                            }
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // TabBar implementation
                    Container(
                      height: 60,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white),
                        borderRadius: BorderRadius.all(Radius.circular(30)),
                      ),
                      child: DefaultTabController(
                        length: 3,
                        initialIndex: _selectedTabIndex,
                        child: TabBar(
                          onTap: (index) {
                            setState(() {
                              _selectedTabIndex = index;
                            });
                            // Refresh bookings based on selected tab
                            if (vehicleSno != null &&
                                user?.serviceProviders != null &&
                                user!.serviceProviders.isNotEmpty) {
                              context.read<HomeBloc>().add(
                                FetchVehicleBookingsEvent(
                                  serviceProviderSno: user?.serviceProviders[0]['service_providers_sno'],
                                  vehicleSno: vehicleSno,
                                  filterType: index, // Pass the tab index as filter type
                                ),
                              );
                            }
                          },
                          indicator: BoxDecoration(), // Remove default indicator
                          tabs: [
                            _buildTab("Active", 0),
                            _buildTab("Inactive", 1),
                            _buildTab("All Trucks", 2),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20),
                    AppText(text: "My Deliveries", fontSize: 18),
                    SizedBox(height: 20),
                    BlocBuilder<HomeBloc, HomeState>(
                      builder: (context, state) {
                        print('Delivery BlocBuilder state: $state');
                        if (state is VehicleBookingLoading) {
                          return Center(child: CircularProgressIndicator());
                        } else if (state is VehicleBookingLoaded) {
                          // Filter bookings based on selected tab
                          final filteredBookings = _filterBookings(state.bookings, _selectedTabIndex);

                          if (filteredBookings.isEmpty) {
                            return _buildNoBookingsFound();
                          }

                          // Display counts in tab titles
                          final activeCount = state.bookings.where((b) => b.bookingStatusCd != 78).length;
                          final inactiveCount = state.bookings.where((b) => b.bookingStatusCd == 78).length;
                          final totalCount = state.bookings.length;

                          return Expanded(
                            child: ListView.builder(
                              itemCount: filteredBookings.length,
                              itemBuilder: (context, index) {
                                final booking = filteredBookings[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: Container(
                                    height: MediaQuery.of(context).size.height * 0.4,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      border: Border.all(color: AppColors.borderDark),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(left: 10),
                                                child: AppText(
                                                  text: '${bookingDateTimeFormat(booking.bookingTime)}',
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const Spacer(),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColors.borderDark,
                                                  borderRadius: BorderRadius.only(
                                                    bottomLeft: Radius.circular(10),
                                                    topRight: Radius.circular(10),
                                                  ),
                                                ),
                                                child: Padding(
                                                  padding: EdgeInsets.all(5),
                                                  child: AppText(
                                                    text: '${booking.distance?.toInt() ?? "N/A"} kms',
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: AppColors.gradient5,
                                                  begin: Alignment.centerLeft,
                                                  end: Alignment.centerRight,
                                                ),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              width: double.infinity,
                                              height: MediaQuery.of(context).size.height * 0.08,
                                              child: Padding(
                                                padding: const EdgeInsets.all(10),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: Text(
                                                        booking.pickupLocation?['city'] ?? 'N/A',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 14,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons.arrow_forward_rounded,
                                                      color: AppColors.white,
                                                    ),
                                                    Expanded(
                                                      flex: 2,
                                                      child: Text(
                                                        booking.dropLocation?['city'] ?? 'N/A',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 14,
                                                        ),
                                                        textAlign: TextAlign.right,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: AppColors.gradient6,
                                                  begin: Alignment.centerLeft,
                                                  end: Alignment.centerRight,
                                                ),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              width: double.infinity,
                                              height: MediaQuery.of(context).size.height * 0.08,
                                              child: Padding(
                                                padding: const EdgeInsets.all(10),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      flex: 1,
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          AppText(
                                                            text: "Pick up Date",
                                                            fontSize: 13,
                                                          ),
                                                          Text(
                                                            '${bookingDateTimeFormat(booking.bookingTime)}',
                                                            style: TextStyle(
                                                              color: Colors.white,
                                                              fontSize: 13,
                                                            ),
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 1,
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        children: [
                                                          AppText(
                                                            text: "Delivery Date",
                                                            fontSize: 13,
                                                          ),
                                                          Text(
                                                            '${bookingDateTimeFormat(booking.expiryTime)}',
                                                            style: TextStyle(
                                                              color: Colors.white,
                                                              fontSize: 13,
                                                            ),
                                                            overflow: TextOverflow.ellipsis,
                                                            textAlign: TextAlign.right,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 10),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.shopping_bag_rounded,
                                                        color: Colors.white,
                                                        size: 16,
                                                      ),
                                                      SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          booking.goodsInfo?['types_of_goods'] ?? "N/A",
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.monitor_weight_rounded,
                                                        color: Colors.white,
                                                        size: 16,
                                                      ),
                                                      SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          "${booking.goodsInfo?['weight_of_goods'] ?? ''} ${booking.goodsInfo?['weight_type_sno'] ?? 'N/A'}",
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 12,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),

                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.keyboard_arrow_down_rounded,
                                                  color: Colors.white,
                                                  size: 16,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Divider(color: AppColors.borderDark),
                                          Padding(
                                            padding: const EdgeInsets.only(right: 8, left: 8),
                                            child: Row(
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: AppColors.gradient5,
                                                      begin: Alignment.centerLeft,
                                                      end: Alignment.centerRight,
                                                    ),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: AppColors.borderDark),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(5),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        AppText(
                                                          text: "Status",
                                                          fontSize: 14,
                                                        ),
                                                        AppText(
                                                          text: booking.bookingStatusCd.toString(),
                                                          fontSize: 14,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: () {
                                                    if (booking.bookingStatusCd == 77) {
                                                      return Button(
                                                        color: Colors.white,
                                                        backgroundColor: AppColors.errorButton,
                                                        label: "Open",
                                                        onPressed: () {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => RouteDetails(
                                                                serviceBookingSno: booking.serviceBookingSno,
                                                                vehicleSno: vehicleSno,
                                                                booking: booking,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        height: 50,
                                                      );
                                                    } else if (booking.bookingStatusCd == 78) {
                                                      return Container(
                                                        alignment: Alignment.center,
                                                        child: AppText(
                                                          text: "Completed",
                                                          fontSize: 14,
                                                          color: Colors.green,
                                                        ),
                                                      );
                                                    } else {
                                                      if (booking.driverSno == null) {
                                                        return Container(
                                                          alignment: Alignment.center,
                                                          child: AppText(
                                                            text: "Waiting for driver",
                                                            fontSize: 14,
                                                            color: Colors.red,
                                                          ),
                                                        );
                                                      } else {
                                                        return Button(
                                                          color: Colors.white,
                                                          backgroundColor: AppColors.errorButton,
                                                          label: "Start Drive",
                                                          onPressed: () async {
                                                            final user = await _getUserDetails();
                                                            if (user != null) {
                                                              context.read<HomeBloc>().add(
                                                                StartDriveEvent(
                                                                  serviceBookingSno: booking.serviceBookingSno!,
                                                                  updatedBy: user.userProfileSno!,
                                                                  updatedTime: DateFormat('yyyy-MM-dd HH:mm:ss')
                                                                      .format(DateTime.now()),
                                                                ),
                                                              );

                                                              if (vehicleSno != null) {
                                                                setState(() {
                                                                  isTrackingActive = true;
                                                                });
                                                                _homeBloc.add(
                                                                    StartLocationTrackingEvent(vehicleSno: vehicleSno));
                                                              }
                                                            }
                                                          },
                                                          height: 50,
                                                        );
                                                      }
                                                    }
                                                  }(),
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
                          );
                        } else if (state is VehicleBookingError) {
                          return Center(
                            child: AppText(
                              text: state.message,
                              fontSize: 16,
                              color: Colors.red,
                            ),
                          );
                        }
                        return Center(child: CircularProgressIndicator());
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNoBookingsFound() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '📦',
            style: TextStyle(fontSize: 100),
          ),
          SizedBox(height: 16),
          Text(
            'No Bookings Found',
            style: TextStyle(
              color: OrderTheme.whiteColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You currently have no delivery assignments for your vehicle.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}