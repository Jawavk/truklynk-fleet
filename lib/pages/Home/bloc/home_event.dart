
abstract class HomeEvent {}

class LoadDeliveryData extends HomeEvent {}

class SelectButtonEvent extends HomeEvent {
  final String selectedButton;
  SelectButtonEvent({required this.selectedButton});
}

class ToggleDropdownEvent extends HomeEvent {
  final bool isOpen;
  ToggleDropdownEvent({required this.isOpen});
}


class UpdateVehicleLocationEvent extends HomeEvent {
  final int vehicleSno;
  final double lat;
  final double lng;
  final String heading;

  UpdateVehicleLocationEvent({
    required this.vehicleSno,
    required this.lat,
    required this.lng,
    this.heading = "0"
  });
}

class StartLocationTrackingEvent extends HomeEvent {
  final int? vehicleSno;

  StartLocationTrackingEvent({this.vehicleSno});
}

class StopLocationTrackingEvent extends HomeEvent {}


class FetchVehicleBookingsEvent extends HomeEvent {
  int? serviceProviderSno;
  int? vehicleSno;
  int? filterType;
  FetchVehicleBookingsEvent({required this.serviceProviderSno, this.vehicleSno, this.filterType});
}

class FetchVehicleSnoEvent extends HomeEvent {
  final String vehicleId;

  FetchVehicleSnoEvent({required this.vehicleId});
}

class ToggleErrorDropdownEvent extends HomeEvent {
  final bool showErrorDetails;
  ToggleErrorDropdownEvent({required this.showErrorDetails});
}

class SelectDriverEvent extends HomeEvent {
  final int selectedDriverIndex;

  SelectDriverEvent({required this.selectedDriverIndex});
}

class StartDriveEvent extends HomeEvent {
  final int serviceBookingSno;
  final int updatedBy;
  final String updatedTime;

  StartDriveEvent({
    required this.serviceBookingSno,
    required this.updatedBy,
    required this.updatedTime,
  });
}


class CompleteDriveEvent extends HomeEvent {
  final int serviceBookingSno;
  final int updatedBy;
  final String updatedTime;

  CompleteDriveEvent({
    required this.serviceBookingSno,
    required this.updatedBy,
    required this.updatedTime,
  });
}


class GenerateWeekDataEvent extends HomeEvent {}

class FetchDeliveryRequests extends HomeEvent {}


