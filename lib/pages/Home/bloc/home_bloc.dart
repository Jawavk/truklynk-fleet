import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../services/background_location_service.dart';
import '../data/models/delivery_model.dart';
import '../data/repository/home_repo.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeRepo homeRepo = HomeRepo();
  HomeBloc() : super(HomeInitial()) {
    on<SelectButtonEvent>(_onSelectButtonEvent);
    on<ToggleDropdownEvent>(_onToggleDropdownEvent);
    on<ToggleErrorDropdownEvent>(_onToggleErrorDropdownEvent);
    on<GenerateWeekDataEvent>(_onGenerateWeekDataEvent);
    on<FetchDeliveryRequests>(_onFetchDeliveryRequests);
    on<LoadDeliveryData>(_onLoadDeliveryData);
    on<SelectDriverEvent>(_onSelectDriverEvent);
    on<FetchVehicleSnoEvent>(_onFetchVehicleSnoEvent);
    on<StartDriveEvent>(_onStartDriveEvent);
    on<FetchVehicleBookingsEvent>(_onFetchVehicleBookingsEvent);
    on<UpdateVehicleLocationEvent>(_onUpdateVehicleLocationEvent);
    on<StartLocationTrackingEvent>(_onStartLocationTrackingEvent);
    on<CompleteDriveEvent>(_onCompleteDriveEvent);
    on<StopLocationTrackingEvent>(_onStopLocationTrackingEvent);
  }



  Future<void> _onSelectButtonEvent(
      SelectButtonEvent event, Emitter<HomeState> emit) async {
    emit(HomeButtonSelectedState(
      selectedButton: event.selectedButton,
      isDropdownOpen: false,
    ));
  }

  // Handle the ToggleDropdownEvent, which toggles the dropdown and error details
  Future<void> _onToggleDropdownEvent(
      ToggleDropdownEvent event, Emitter<HomeState> emit) async {
    if (state is HomeButtonSelectedState) {
      final currentState = state as HomeButtonSelectedState;
      emit(HomeButtonSelectedState(
        selectedButton: currentState.selectedButton,
        isDropdownOpen: event.isOpen,
      ));
    }
  }

  Future<void> _onLoadDeliveryData(
      LoadDeliveryData event,
      Emitter<HomeState> emit,
      ) async {
    final deliveries = [
      Delivery(
        timeAgo: "16:08:47",
        distance: 150,
        pickupCity: "Mumbai",
        deliveryCity: "Delhi",
        pickupDate: "2025/03/07 08:00 am",
        deliveryDate: "2025/03/10 08:00 am",
        category: "Vegetables",
        weight: 12,
        orderStatus: "Not Started",
      ),
      Delivery(
        timeAgo: "12:15:30",
        distance: 300,
        pickupCity: "Bangalore",
        deliveryCity: "Chennai",
        pickupDate: "2025/03/08 10:00 am",
        deliveryDate: "2025/03/11 10:00 am",
        category: "Electronics",
        weight: 25,
        orderStatus: "In Progress",
      ),
      Delivery(
        timeAgo: "5:45:12",
        distance: 500,
        pickupCity: "Hyderabad",
        deliveryCity: "Pune",
        pickupDate: "2025/03/09 12:00 pm",
        deliveryDate: "2025/03/12 12:00 pm",
        category: "Furniture",
        weight: 50,
        orderStatus: "Completed",
      ),
    ];
    emit(DeliveryLoaded(deliveries: deliveries)); // Emit the DeliveryLoaded state
  }

  Future<void> _onStartDriveEvent(
      StartDriveEvent event, Emitter<HomeState> emit) async {
    emit(VehicleBookingLoading());
    try {
      final Map<String, dynamic> data = {
        "booking_status_name": "Started",
        "service_booking_sno": event.serviceBookingSno,
        "updated_by": event.updatedBy,
        "updated_time": event.updatedTime,
        "isSendNotification": true,
      };
      print('data$data');
      await homeRepo.updateBookingStatus(data);
      // Refetch bookings to update the UI
      final currentState = state;
      if (currentState is VehicleBookingLoaded) {
        final bookings = await homeRepo.fetchVehicleBookings({
          "serviceProviderSno": currentState.bookings.first.serviceProviderInfo?['service_provider_sno'],
          "vehicleSno": currentState.bookings.first.vehicleInfo?['vehicle_sno'],
        });
        emit(VehicleBookingLoaded(bookings: bookings));
      }
    } catch (e) {
      print('Error starting drive: $e');
      emit(VehicleBookingError(message: e.toString()));
    }
  }

  Future<void> _onCompleteDriveEvent(
      CompleteDriveEvent event, Emitter<HomeState> emit) async {
    emit(VehicleBookingLoading());
    try {
      final Map<String, dynamic> data = {
        "booking_status_name": "Completed",
        "service_booking_sno": event.serviceBookingSno,
        "updated_by": event.updatedBy,
        "updated_time": event.updatedTime,
        "isSendNotification": true,
      };
      print('datas$data');
      await homeRepo.updateBookingStatus(data);
      // Refetch bookings to update the UI
      final currentState = state;
      if (currentState is VehicleBookingLoaded) {
        final bookings = await homeRepo.fetchVehicleBookings({
          "serviceProviderSno": currentState.bookings.first.serviceProviderInfo?['service_provider_sno'],
          "vehicleSno": currentState.bookings.first.vehicleInfo?['vehicle_sno'],
        });
        emit(VehicleBookingLoaded(bookings: bookings));
      }
    } catch (e) {
      print('Error starting drive: $e');
      emit(VehicleBookingError(message: e.toString()));
    }
  }

  Future<void> _onStartLocationTrackingEvent(
      StartLocationTrackingEvent event,
      Emitter<HomeState> emit
      ) async {
    try {
      if (event.vehicleSno != null) {
        await BackgroundLocationService.startTracking(event.vehicleSno!);
        emit(LocationTrackingState(isTracking: true));
      }
    } catch (e) {
      print('Error starting location tracking: $e');
    }
  }

  Future<void> _onStopLocationTrackingEvent(
      StopLocationTrackingEvent event,
      Emitter<HomeState> emit
      ) async {
    try {
      await BackgroundLocationService.stopTracking();
      emit(LocationTrackingState(isTracking: false));
    } catch (e) {
      print('Error stopping location tracking: $e');
    }
  }

  Future<void> _onFetchVehicleSnoEvent(
      FetchVehicleSnoEvent event,
      Emitter<HomeState> emit,
      ) async {
    print('jawa${event.vehicleId}');
    try {
      print('jawa${event.vehicleId}');
      final vehicleSno = await homeRepo.getVehicleSno(event.vehicleId);
      print('vehicles_Sno${jsonEncode(vehicleSno)}');
      emit(VehicleSnoFetchedState(vehicleSno: vehicleSno));
    } catch (e) {
      print('Error fetching vehicle_sno: $e');
      emit(VehicleSnoFetchedState(vehicleSno: null)); // Emit null in case of error
    }
  }

  Future<void> _onToggleErrorDropdownEvent(
      ToggleErrorDropdownEvent event, Emitter<HomeState> emit) async {
    emit(HomeButtonSelected(
      showErrorDetails: event.showErrorDetails,
    ));
  }

  Future<void> _onSelectDriverEvent(
      SelectDriverEvent event, Emitter<HomeState> emit) async {
    emit(HomeDriverSelectionState(
      selectedDriverIndex: event.selectedDriverIndex,
      isButtonEnabled: true, // Enable the button when a driver is selected
    ));
  }


  Future<void> _onUpdateVehicleLocationEvent(
      UpdateVehicleLocationEvent event,
      Emitter<HomeState> emit
      ) async {
    try {
      final locationData = {
        'vehicle_sno': event.vehicleSno,
        'lat': event.lat,
        'lng': event.lng,
        'heading': event.heading,
        'updated_on': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'status': 81
      };

      final result = await homeRepo.updateVehicleLocation(locationData);
      print('Location update result: $result');
    } catch (e) {
      print('Error in _onUpdateVehicleLocationEvent: $e');
    }
  }

  Future<void> _onFetchVehicleBookingsEvent(
      FetchVehicleBookingsEvent event, Emitter<HomeState> emit) async {
    emit(VehicleBookingLoading());

    try {
      final Map<String, dynamic> data = {
        "serviceProviderSno": event.serviceProviderSno,
        "vehicleSno": event.vehicleSno,
      };
      print('Data being sent: $data');

      final bookings = await homeRepo.fetchVehicleBookings(data);
      print('bookingssss${jsonEncode(bookings)}');
      emit(VehicleBookingLoaded(bookings: bookings));
    } catch (e) {
      print('Error fetching vehicle bookings: $e');
      emit(VehicleBookingError(message: e.toString()));
    }
  }

  // Handle GenerateWeekDataEvent, can be implemented later
  Future<void> _onGenerateWeekDataEvent(
      GenerateWeekDataEvent event, Emitter<HomeState> emit) async {
    // TODO: Implement this method when needed
  }



  // Handle FetchDeliveryRequests, can be implemented later
  Future<void> _onFetchDeliveryRequests(
      FetchDeliveryRequests event, Emitter<HomeState> emit) async {
    // TODO: Implement this method when needed
  }
}

