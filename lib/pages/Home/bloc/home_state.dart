
import '../data/models/delivery_model.dart';
import '../data/models/home_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeButtonSelectedState extends HomeState {
  final String selectedButton;
  final bool isDropdownOpen;

  HomeButtonSelectedState({
    required this.selectedButton,
    required this.isDropdownOpen,
  });
}

class VehicleLocationUpdated extends HomeState {
  final double lat;
  final double lng;

  VehicleLocationUpdated({required this.lat, required this.lng});
}

class LocationTrackingState extends HomeState {
  final bool isTracking;

  LocationTrackingState({required this.isTracking});
}

class VehicleBookingLoading extends HomeState {}

class VehicleBookingLoaded extends HomeState {
  final List<VehicleBooking> bookings;

  VehicleBookingLoaded({required this.bookings});
}

class VehicleBookingError extends HomeState {
  final String message;

  VehicleBookingError({required this.message});
}

class HomeButtonSelected extends HomeState {
  final bool showErrorDetails;

  HomeButtonSelected({required this.showErrorDetails});
}

class DeliveryLoaded extends HomeState {
  final List<Delivery> deliveries;
  DeliveryLoaded({required this.deliveries});
}

class VehicleSnoFetchedState extends HomeState {
  final int? vehicleSno;

  VehicleSnoFetchedState({required this.vehicleSno});
}


class HomeDriverSelectionState extends HomeState {
  final int selectedDriverIndex;
  final bool isButtonEnabled;

  HomeDriverSelectionState({
    required this.selectedDriverIndex,
    this.isButtonEnabled = false,
  });
}
