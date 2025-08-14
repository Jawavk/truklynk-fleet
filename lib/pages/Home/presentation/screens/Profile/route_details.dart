import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show cos, sqrt, asin, pow, sin, pi;
import 'package:another_stepper/dto/stepper_data.dart';
import 'package:another_stepper/widgets/another_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../../services/background_location_service.dart';
import '../../../../../services/token_service.dart';
import '../../../../../utils/helper_functions.dart';
import '../../../../../utils/helper_model.dart';
import '../../../../Auth/data/models/auth_model.dart';
import '../../../bloc/home_bloc.dart';
import '../../../bloc/home_event.dart';
import '../../../bloc/order_bloc/order_bloc.dart';
import '../../../bloc/order_bloc/order_event.dart';
import '../../../bloc/order_bloc/order_state.dart';
import '../../../data/models/home_model.dart';
import '../../../data/models/journey_details.dart';
import '../../../data/models/map.dart';
import '../../../data/repository/home_repo.dart';
import '../../constants/order_theme.dart';
import 'File_Upload.dart';

class RouteDetails extends StatefulWidget {
  int? serviceBookingSno;
  int? vehicleSno;
  final VehicleBooking? booking;

  RouteDetails({super.key, this.serviceBookingSno, this.vehicleSno, this.booking});

  @override
  State<RouteDetails> createState() => _RouteDetailsState();
}

class _RouteDetailsState extends State<RouteDetails> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  Future<InitMap>? _mapStyleFuture;
  late OrderBloc orderBloc;
  Set<Marker> markers = {};
  TokenService tokenService = TokenService();
  Set<Polyline> polylines = {};
  final String googleMapsApiKey = 'AIzaSyCq3n0PuZCtun6j0kiLnprf0mEqgQOvGls';
  BitmapDescriptor? vehicleIcon;
  Marker? vehicleMarker;
  StreamSubscription? _locationSubscription;
  bool isInitialPositionSet = false;
  List<LatLng> routePoints = [];
  bool isShowingHistory = false;
  DateTime historyStartDate = DateTime.now().subtract(const Duration(hours: 24));
  DateTime historyEndDate = DateTime.now();
  final HomeRepo homeRepo = HomeRepo();
  bool isLoading = false;
  final HomeBloc _homeBloc = HomeBloc();

  @override
  void initState() {
    super.initState();
    orderBloc = OrderBloc()
      ..add(GetJourneyDetails(service_booking_sno: widget.serviceBookingSno));
    _mapStyleFuture = _loadMapStyle();
    _loadVehicleMarker();
    _listenForLocationUpdates();
    final prettyJson = JsonEncoder.withIndent('  ').convert(widget.booking);
    debugPrint(prettyJson, wrapWidth: 9999);

    print('widget${jsonEncode(widget.booking)}');
    if (widget.vehicleSno != null) {
      BackgroundLocationService.startTracking(widget.vehicleSno!);
      _loadLastKnownLocation();
    }
  }

  Future<Createuser?> _getUserDetails() async {
    return await tokenService.getUser();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    orderBloc.close();
    super.dispose();
  }

  Future<void> _loadLastKnownLocation() async {
    if (widget.vehicleSno == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      final lastLocation = await homeRepo.getLastVehicleLocation(widget.vehicleSno!);
      if (lastLocation != null) {
        final double lat = lastLocation['lat'];
        final double lng = lastLocation['lng'];
        final String heading = lastLocation['heading'] ?? "0";
        _updateVehiclePosition(lat, lng, double.tryParse(heading) ?? 0.0);
        final GoogleMapController controller = await _controller.future;
        controller.animateCamera(CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15));
      }
    } catch (e) {
      print('Error loading last known location: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadLocationHistory() async {
    if (widget.vehicleSno == null) return;

    setState(() {
      isLoading = true;
      isShowingHistory = true;
    });

    try {
      final locationHistory = await homeRepo.getVehicleLocationHistory(
          widget.vehicleSno!, historyStartDate, historyEndDate);

      if (locationHistory.isNotEmpty) {
        routePoints.clear();
        for (var location in locationHistory) {
          routePoints.add(LatLng(location['lat'], location['lng']));
        }
        setState(() {
          polylines.clear();
          polylines.add(
            Polyline(
              polylineId: const PolylineId('history_route'),
              points: routePoints,
              color: Colors.orange,
              width: 5,
            ),
          );
        });
        if (routePoints.isNotEmpty) {
          _fitMapToRoute(routePoints);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No location history found for the selected time period')));
      }
    } catch (e) {
      print('Error loading location history: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading location history: $e')));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _fitMapToRoute(List<LatLng> points) async {
    if (points.isEmpty) return;

    double minLat = 90;
    double maxLat = -90;
    double minLng = 180;
    double maxLng = -180;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng));
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  void _showHistoryDatePicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Time Period'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Last 1 Hour'),
              onTap: () {
                setState(() {
                  historyStartDate = DateTime.now().subtract(const Duration(hours: 1));
                  historyEndDate = DateTime.now();
                });
                Navigator.pop(context);
                _loadLocationHistory();
              },
            ),
            ListTile(
              title: const Text('Last 24 Hours'),
              onTap: () {
                setState(() {
                  historyStartDate = DateTime.now().subtract(const Duration(hours: 24));
                  historyEndDate = DateTime.now();
                });
                Navigator.pop(context);
                _loadLocationHistory();
              },
            ),
            ListTile(
              title: const Text('Last 7 Days'),
              onTap: () {
                setState(() {
                  historyStartDate = DateTime.now().subtract(const Duration(days: 7));
                  historyEndDate = DateTime.now();
                });
                Navigator.pop(context);
                _loadLocationHistory();
              },
            ),
            ListTile(
              title: const Text('Custom Range'),
              onTap: () async {
                Navigator.pop(context);
                await _selectCustomDateRange();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectCustomDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: historyStartDate, end: historyEndDate),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: OrderTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Color(0xFF1A1A1A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        historyStartDate = picked.start;
        historyEndDate = picked.end.add(const Duration(days: 1, seconds: -1));
      });
      _loadLocationHistory();
    }
  }

  Future<void> _loadVehicleMarker() async {
    try {
      vehicleIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(70, 70)),
        'assets/images/car_icon.png',
      );
    } catch (e) {
      debugPrint('Error loading vehicle icon: $e');
      vehicleIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }

  void _listenForLocationUpdates() {
    BackgroundLocationService.connectToBackground((locationData) {
      debugPrint('Received location update: $locationData');
      if (mounted && !isShowingHistory) {
        final lat = locationData['lat'] as double;
        final lng = locationData['lng'] as double;
        final heading = locationData['heading'] as double? ?? 0.0;
        debugPrint('Updating vehicle to: $lat,$lng with heading $heading');
        _updateVehiclePosition(lat, lng, heading);
      }
    });
  }

  void _updateVehiclePosition(double lat, double lng, double heading) async {
    final LatLng position = LatLng(lat, lng);
    setState(() {
      markers.removeWhere((marker) => marker.markerId == const MarkerId('vehicle'));
      markers.add(
        Marker(
          markerId: const MarkerId('vehicle'),
          position: position,
          icon: vehicleIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          rotation: heading,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          zIndex: 2,
          draggable: false,
          infoWindow: const InfoWindow(
            title: 'Vehicle Location',
            snippet: 'Current position of the vehicle',
          ),
        ),
      );
    });

    if (!isInitialPositionSet) {
      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(CameraUpdate.newLatLngZoom(position, 15));
      isInitialPositionSet = true;
    }
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    return sqrt(pow(point1.latitude - point2.latitude, 2) +
        pow(point1.longitude - point2.longitude, 2));
  }

  Future<InitMap> _loadMapStyle() async {
    try {
      Position? position = await checkPermission(LocationAccuracy.low);
      CameraPosition kGooglePlex = CameraPosition(
        target: LatLng(position!.latitude, position.longitude),
        zoom: 13,
      );
      String map_style = await rootBundle.loadString('assets/json/map_style.json');
      return InitMap(cameraPosition: kGooglePlex, map_style: map_style);
    } catch (e) {
      CameraPosition kGooglePlex = const CameraPosition(
        target: LatLng(13.0843, 80.2705),
        zoom: 13,
      );
      String map_style = '';
      try {
        map_style = await rootBundle.loadString('assets/json/map_style.json');
      } catch (e) {
        print('Error loading map style: $e');
      }
      return InitMap(cameraPosition: kGooglePlex, map_style: map_style);
    }
  }

  Future<Position?> checkPermission(LocationAccuracy accuracy) async {
    CustomePermission permission = await checkGpsPermission();
    if (permission.status) {
      try {
        return await getCurrentPosition(accuracy: accuracy);
      } catch (e) {
        toast(message: e.toString());
      }
    } else {
      toast(message: permission.message);
    }
    return null;
  }

  void _addMarkersAndPolyline(JourneyDetails journeyDetails) async {
    print('Adding markers and polyline');
    if (journeyDetails.pickupLocation?.latlng != null && journeyDetails.dropLocation?.latlng != null) {
      print('Pickup and drop locations are not null');
      final LatLng pickupLatLng = LatLng(
        journeyDetails.pickupLocation!.latlng!.latitude!,
        journeyDetails.pickupLocation!.latlng!.longitude!,
      );
      final LatLng dropLatLng = LatLng(
        journeyDetails.dropLocation!.latlng!.latitude!,
        journeyDetails.dropLocation!.latlng!.longitude!,
      );

      markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickupLatLng,
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: journeyDetails.pickupLocation!.address,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );

      markers.add(
        Marker(
          markerId: const MarkerId('drop'),
          position: dropLatLng,
          infoWindow: InfoWindow(
            title: 'Drop Location',
            snippet: journeyDetails.dropLocation!.address,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );

      final polylinePoints = await fetchPolylinePoints(pickupLatLng, dropLatLng, googleMapsApiKey);
      polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: polylinePoints,
          color: Colors.blue,
          width: 5,
        ),
      );
      _updateCameraPosition(pickupLatLng, dropLatLng);
    } else {
      print('Pickup or drop location is null');
      if (journeyDetails.pickupLocation == null) print('Pickup location is null');
      if (journeyDetails.dropLocation == null) print('Drop location is null');
      if (journeyDetails.pickupLocation?.latlng == null) print('Pickup location latlng is null');
      if (journeyDetails.dropLocation?.latlng == null) print('Drop location latlng is null');
    }
  }

  Future<List<LatLng>> fetchPolylinePoints(LatLng origin, LatLng destination, String apiKey) async {
    final String url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final points = data['routes'][0]['overview_polyline']['points'];
      return _decodePolyline(points);
    } else {
      throw Exception('Failed to load polyline');
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  Future<void> _updateCameraPosition(LatLng pickup, LatLng drop) async {
    final GoogleMapController controller = await _controller.future;
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        pickup.latitude < drop.latitude ? pickup.latitude : drop.latitude,
        pickup.longitude < drop.longitude ? pickup.longitude : drop.longitude,
      ),
      northeast: LatLng(
        pickup.latitude > drop.latitude ? pickup.latitude : drop.latitude,
        pickup.longitude > drop.longitude ? pickup.longitude : drop.longitude,
      ),
    );
    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => orderBloc,
      child: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is GetJourneyDetailsState) {
            print('state.journeyDetails${jsonEncode(state.journeyDetails)}');
            _addMarkersAndPolyline(state.journeyDetails);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Scaffold(
              resizeToAvoidBottomInset: true,
              body: _buildMapView(),
              floatingActionButton: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    heroTag: "centerButton",
                    onPressed: () async {
                      if (markers.any((m) => m.markerId == const MarkerId('vehicle'))) {
                        final vehicle =
                        markers.firstWhere((m) => m.markerId == const MarkerId('vehicle'));
                        final GoogleMapController controller = await _controller.future;
                        controller.animateCamera(CameraUpdate.newLatLngZoom(vehicle.position, 15));
                      }
                    },
                    backgroundColor: OrderTheme.primaryColor,
                    child: const Icon(Icons.my_location),
                  ),
                  const SizedBox(height: 16),
                  FloatingActionButton(
                    heroTag: "routeButton",
                    onPressed: () async {
                      if (markers.isNotEmpty) {
                        final GoogleMapController controller = await _controller.future;
                        LatLngBounds bounds = _getBoundsForAllMarkers();
                        controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
                      }
                    },
                    backgroundColor: OrderTheme.secondaryColor,
                    child: const Icon(Icons.route),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  LatLngBounds _getBoundsForAllMarkers() {
    double minLat = 90;
    double maxLat = -90;
    double minLng = 180;
    double maxLng = -180;

    for (Marker marker in markers) {
      if (marker.position.latitude < minLat) minLat = marker.position.latitude;
      if (marker.position.latitude > maxLat) maxLat = marker.position.latitude;
      if (marker.position.longitude < minLng) minLng = marker.position.longitude;
      if (marker.position.longitude > maxLng) maxLng = marker.position.longitude;
    }
    return LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng));
  }

  Widget _buildMapView() {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.grey[900],
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: OrderTheme.whiteColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      isShowingHistory ? 'Location History' : 'Live Tracking',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: OrderTheme.whiteColor,
                      ),
                    ),
                    if (isShowingHistory)
                      Text(
                        ' (${DateFormat('MMM d').format(historyStartDate)} - ${DateFormat('MMM d').format(historyEndDate)})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: OrderTheme.whiteColor,
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.history, color: OrderTheme.whiteColor),
                      onPressed: _showHistoryDatePicker,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    FutureBuilder<InitMap>(
                      future: _mapStyleFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}'));
                        } else if (snapshot.hasData) {
                          return GoogleMap(
                            style: snapshot.data!.map_style,
                            myLocationButtonEnabled: true,
                            zoomControlsEnabled: false,
                            initialCameraPosition: snapshot.data!.cameraPosition,
                            mapType: MapType.normal,
                            markers: markers,
                            polylines: polylines,
                            onMapCreated: (GoogleMapController controller) {
                              if (!_controller.isCompleted) {
                                _controller.complete(controller);
                              }
                            },
                          );
                        } else {
                          return const Center(child: Text('No map data available'));
                        }
                      },
                    ),
                    if (isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.5),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: SingleChildScrollView(
                  child: BlocBuilder<OrderBloc, OrderState>(
                    builder: (context, state) {
                      if (state is GetJourneyDetailsState) {
                        final journeyDetails = state.journeyDetails;
                        LatLng? vehiclePos = markers
                            .firstWhere((m) => m.markerId == const MarkerId('vehicle'),
                            orElse: () => const Marker(markerId: MarkerId('null')))
                            .position;
                        LatLng? pickupPos = journeyDetails.pickupLocation?.latlng != null
                            ? LatLng(journeyDetails.pickupLocation!.latlng!.latitude!,
                            journeyDetails.pickupLocation!.latlng!.longitude!)
                            : null;
                        LatLng? dropPos = journeyDetails.dropLocation?.latlng != null
                            ? LatLng(journeyDetails.dropLocation!.latlng!.latitude!,
                            journeyDetails.dropLocation!.latlng!.longitude!)
                            : null;

                        double progressPercentage =
                        _calculateProgressPercentage(vehiclePos, pickupPos, dropPos);

                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isShowingHistory ? 'Location History' : 'Live Tracking',
                                    style: const TextStyle(
                                      color: OrderTheme.whiteColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Last updated: ${DateFormat('HH:mm:ss').format(DateTime.now())}',
                                    style: const TextStyle(
                                      color: OrderTheme.whiteColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isShowingHistory)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Journey Progress',
                                      style: TextStyle(
                                        color: OrderTheme.whiteColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      height: 10,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[800],
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Stack(
                                        children: [
                                          FractionallySizedBox(
                                            widthFactor: progressPercentage / 100,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: OrderTheme.secondaryColor,
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Pickup',
                                          style: TextStyle(
                                            color: OrderTheme.whiteColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          '${progressPercentage.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            color: OrderTheme.whiteColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Text(
                                          'Delivery',
                                          style: TextStyle(
                                            color: OrderTheme.whiteColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: isShowingHistory
                                  ? _buildHistoryInfo()
                                  : _buildVehicleInfo(journeyDetails),
                            ),
                            const SizedBox(height: 60),
                          ],
                        );
                      } else {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: Colors.black,
            padding: const EdgeInsets.all(10.0),
            child: ElevatedButton(
              onPressed: () async {
                final user = await _getUserDetails();
                print('dadada');
                _homeBloc.add(  // Use the local instance instead of context.read
                  CompleteDriveEvent(
                    serviceBookingSno: widget.serviceBookingSno!,
                    updatedBy: user!.userProfileSno!,
                    updatedTime: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
                  ),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Complete',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  double _calculateHaversineDistance(LatLng point1, LatLng point2) {
    const double R = 6371e3;
    double lat1 = point1.latitude * pi / 180;
    double lat2 = point2.latitude * pi / 180;
    double deltaLat = (point2.latitude - point1.latitude) * pi / 180;
    double deltaLon = (point2.longitude - point1.longitude) * pi / 180;

    double a = sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2);
    double c = 2 * asin(sqrt(a));
    return R * c;
  }

  double _calculateProgressPercentage(LatLng? vehiclePos, LatLng? pickup, LatLng? drop) {
    if (vehiclePos == null || pickup == null || drop == null) return 0.0;

    double totalDistance = _calculateHaversineDistance(pickup, drop);
    double distanceTraveled = _calculateHaversineDistance(pickup, vehiclePos);

    if (totalDistance == 0) return 0.0;
    double percentage = (distanceTraveled / totalDistance) * 100;
    return percentage.clamp(0.0, 100.0);
  }

  Widget _buildVehicleInfo(JourneyDetails journeyDetails) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VEHICLE DETAILS',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: OrderTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.local_shipping, color: OrderTheme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      journeyDetails.plateNumber ?? 'N/A',
                      style: const TextStyle(
                        color: OrderTheme.whiteColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      journeyDetails.driverName ?? 'N/A',
                      style: const TextStyle(color: OrderTheme.textGrey, fontSize: 14),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: OrderTheme.secondaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${journeyDetails.totalWeight ?? 0} ${journeyDetails.weightType ?? 'kg'}',
                  style: const TextStyle(
                    color: OrderTheme.secondaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'JOURNEY DETAILS',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          _buildLocationItem(
            icon: Icons.location_on,
            iconColor: Colors.green,
            title: 'Pickup Location',
            address: journeyDetails.pickupLocation?.address ?? 'N/A',
            city: journeyDetails.pickupLocation?.city ?? 'N/A',
          ),
          const SizedBox(height: 16),
          _buildLocationItem(
            icon: Icons.location_on,
            iconColor: Colors.red,
            title: 'Drop Location',
            address: journeyDetails.dropLocation?.address ?? 'N/A',
            city: journeyDetails.dropLocation?.city ?? 'N/A',
          ),
          const SizedBox(height: 16),
          if (journeyDetails.journeyDetails != null && journeyDetails.journeyDetails!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JOURNEY STATUS',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ...journeyDetails.journeyDetails!
                    .map((detail) => _buildJourneyStatusItem(detail))
                    .toList(),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLocationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String address,
    required String city,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: OrderTheme.whiteColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                address,
                style: const TextStyle(color: OrderTheme.textGrey, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                city,
                style: const TextStyle(color: OrderTheme.textGrey, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJourneyStatusItem(JourneyDetail detail) {
    final IconData statusIcon = detail.icon != null ? _getIconData(detail.icon!) : Icons.circle;
    final Color statusColor = detail.finished == true
        ? OrderTheme.lightGreen
        : detail.activeIndex == 1
        ? OrderTheme.secondaryColor
        : Colors.grey;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.status ?? 'N/A',
                  style: TextStyle(
                    color: detail.finished == true ? OrderTheme.lightGreen : OrderTheme.whiteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (detail.createdOn != null)
                  Text(
                    DateFormat('MMM d, yyyy • HH:mm').format(detail.createdOn!),
                    style: const TextStyle(color: OrderTheme.textGrey, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (detail.finished == true)
            const Icon(Icons.check_circle, color: OrderTheme.lightGreen, size: 20),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'truck_load':
        return Icons.local_shipping;
      case 'location':
        return Icons.location_on;
      case 'check':
        return Icons.check_circle;
      case 'time':
        return Icons.access_time;
      default:
        return Icons.circle;
    }
  }

  Widget _buildHistoryInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'HISTORY DETAILS',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            'Start Date: ${DateFormat('MMM d, yyyy HH:mm').format(historyStartDate)}',
            style: const TextStyle(color: OrderTheme.whiteColor, fontSize: 14),
          ),
          Text(
            'End Date: ${DateFormat('MMM d, yyyy HH:mm').format(historyEndDate)}',
            style: const TextStyle(color: OrderTheme.whiteColor, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(width: 16, height: 16, color: Colors.orange),
              const SizedBox(width: 8),
              const Text(
                'Historical Route',
                style: TextStyle(color: OrderTheme.whiteColor, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Points: ${routePoints.length}',
            style: const TextStyle(color: OrderTheme.whiteColor, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isShowingHistory = false;
                polylines.clear();
                routePoints.clear();
              });
              _loadLastKnownLocation();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: OrderTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Return to Live Tracking'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String icon,
    required String title,
    required String subtitle,
    required String time,
    required bool isCompleted,
    required bool isActive,
    required bool showDropdown,
    Widget? dropdownContent,
  }) {
    return IntrinsicHeight(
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
                    border: Border.all(
                      width: 2,
                      color: isCompleted ? OrderTheme.secondaryColor : OrderTheme.whiteColor,
                    ),
                    color: isCompleted ? OrderTheme.secondaryColor : Colors.transparent,
                  ),
                  child: ClipOval(
                    child: Center(
                      child: Image.asset(
                        icon,
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                        color: isCompleted ? OrderTheme.whiteColor : null,
                      ),
                    ),
                  ),
                ),
                if (!isActive)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted ? OrderTheme.secondaryColor : Colors.grey[700],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: OrderTheme.whiteColor,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: OrderTheme.textGrey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showDropdown)
                        IconButton(
                          icon: Icon(
                            isActive ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: OrderTheme.whiteColor,
                          ),
                          onPressed: () {},
                        ),
                      Text(
                        time,
                        style: TextStyle(
                          color: isCompleted ? OrderTheme.lightGreen : OrderTheme.secondaryColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (isActive && dropdownContent != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: dropdownContent,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}