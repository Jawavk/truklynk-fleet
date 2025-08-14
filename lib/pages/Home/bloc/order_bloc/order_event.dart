import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class OrderEvent {}

class DragEvent extends OrderEvent {
  double dragPosition;
  DragEvent({required this.dragPosition});
}

class GetJourneyDetails extends OrderEvent {
  int? service_booking_sno;
  GetJourneyDetails({this.service_booking_sno});
}


class UpdateRemainingTime extends OrderEvent {
  final double distance;
  final double decrementDistance;
  UpdateRemainingTime({required this.distance,required this.decrementDistance});
}



class DrawRouteEvent extends OrderEvent {
  final LatLng pickupLocation;
  final LatLng dropLocation;

  DrawRouteEvent({required this.pickupLocation, required this.dropLocation});
}

class LoadOrderMap extends OrderEvent {}

class DriverRouteEvent extends OrderEvent {
  final int serviceBookingSno;
  final int vehicleSno;
  final double totalKm;
  DriverRouteEvent({required this.serviceBookingSno, required this.vehicleSno, required this.totalKm});
}


class UpdateRouteEvent extends OrderEvent {
  final double latitude;
  final double longitude;
  final List media;
  final String updatedOn;
  final int driverRouteSno;
  UpdateRouteEvent({required this.latitude, required this.longitude, required this.media,required this.updatedOn,required this.driverRouteSno});
}

class PickFiles extends OrderEvent {
  final File file;
  PickFiles(this.file);
}

class UploadFile extends OrderEvent {
  final File file;
  UploadFile(this.file);
}
class GetDriverRouteEvent extends OrderEvent {
  final int serviceBookingSno;
  GetDriverRouteEvent({required this.serviceBookingSno});
}


