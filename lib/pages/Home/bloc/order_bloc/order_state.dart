import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../data/models/get_driver_route_model.dart';
import '../../data/models/journey_details.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}



class Suggestion extends OrderState {
  final String name;
  final LatLng? location;
  final String? placeId;
  final bool isEditingPicking;
  final String? city; // City name
  final String? state; // State name
  final String? country;

  Suggestion(
      {required this.name,
        required this.location,
        required this.placeId,
        required this.isEditingPicking,
        required this.city,
        required this.state,
        required this.country});
}

class CurrentLocation extends OrderState {
  final String name;
  final LatLng? location;
  final String? placeId;
  final bool isEditingPicking;
  final String? city; // City name
  final String? state; // State name
  final String? country;
  CurrentLocation(
      {required this.name,
        required this.location,
        required this.placeId,
        required this.isEditingPicking,
        required this.city,
        required this.state,
        required this.country});
}


class FetchPolyLineState extends OrderState {
  final List<LatLng> polyLineSteps; // List of Suggestion objects
  FetchPolyLineState({required this.polyLineSteps});
}

class GetJourneyDetailsLoading extends OrderState {}

class GetJourneyDetailsSuccess extends OrderState {
  final JourneyDetailsModel journeyDetailsModel;

  GetJourneyDetailsSuccess({required this.journeyDetailsModel});
}

class GetJourneyDetailsError extends OrderState {
  final String message;

  GetJourneyDetailsError({required this.message});
}

class DragState extends OrderState {
  double dragPosition;
  DragState({required this.dragPosition});
}


class OrderLoading extends OrderState {}

class OrderUpdated extends OrderState {
  final double remainingDistance;
  final String formattedDistance;

  OrderUpdated({
    required this.remainingDistance,
    required this.formattedDistance,
  });
}

class PolyState extends OrderState {
  final Set<Polyline> polylines;

  PolyState({required this.polylines});
}

class GetJourneyDetailsState extends OrderState {
  JourneyDetails journeyDetails;
  GetJourneyDetailsState({required this.journeyDetails});
}

class RouteSuccess extends OrderState {
  final String message;


  RouteSuccess({this.message = 'Driver route inserted successfully!'});
}



class OrderFailure extends OrderState {
  final String message;

  OrderFailure({required this.message});
}

class OrderFilePicked extends OrderState {
  final File file;
  OrderFilePicked({required this.file});
}

class OrderUploading extends OrderState {}

class OrderUploadSuccess extends OrderState {}

class OrderUploadFailure extends OrderState {
  final String error;
  OrderUploadFailure({required this.error});
}

class RouteState extends OrderState {
  final List<GetDriverRoute> getDriverRoute; // Change to GetAssignBooking type

  RouteState({
    required this.getDriverRoute,
  });

  // CopyWith method
  RouteState copyWith({
    List<GetDriverRoute>? getDriverRoute,
  }) {
    return RouteState(
      getDriverRoute: getDriverRoute ?? this.getDriverRoute,
    );
  }
}

class DistanceState extends OrderState {
  final double remainingDistance;
  final String formattedDistance;

  DistanceState({
    required this.remainingDistance,
    required this.formattedDistance,
  });
}


