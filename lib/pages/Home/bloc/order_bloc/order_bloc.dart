import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../data/models/journey_details.dart';
import '../../data/repository/home_repo.dart';
import 'order_event.dart';
import 'order_state.dart';
import 'package:http/http.dart' as http;

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  static const double speed = 60;
  static const double timeSlice = 0.25;

  HomeRepo homeRepo = HomeRepo();

  OrderBloc() : super(OrderInitial()) {
    on<PickFiles>(_onPickFiles);
    on<DragEvent>(_onDrag);
    on<UploadFile>(_onUploadFile);
    on<GetJourneyDetails>(_onGetJourneyDetails);
    on<DrawRouteEvent>(_mapDrawRouteToState);
  }

  Future<void> _onPickFiles(PickFiles event, Emitter<OrderState> emit) async {
    try {
      emit(OrderFilePicked(file: event.file));
    } catch (e) {
      emit(OrderUploadFailure(error: e.toString()));
    }
  }

  Future<void> _onUploadFile(UploadFile event, Emitter<OrderState> emit) async {
    try {
      emit(OrderUploading());
      await Future.delayed(const Duration(seconds: 2)); // Simulated upload
      emit(OrderUploadSuccess());
    } catch (e) {
      emit(OrderUploadFailure(error: e.toString()));
    }
  }



  Future<void> _onDrag(DragEvent event, Emitter<OrderState> emit) async {
    emit(DragState(dragPosition: event.dragPosition));
  }



  Future<void> _mapDrawRouteToState(DrawRouteEvent event,
      Emitter<OrderState> emit) async {
    const apiKey = 'AIzaSyCq3n0PuZCtun6j0kiLnprf0mEqgQOvGls';

    LatLng? origin;
    LatLng? destination;

    origin = event.pickupLocation;
    destination = event.dropLocation;

    double? originLat = origin?.latitude;
    double? originLng = origin?.longitude;
    double? destinationLat = destination?.latitude;
    double? destinationLng = destination?.longitude;

    print('event ${event.pickupLocation}');

    final url = 'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=$originLat,$originLng'
        '&destination=$destinationLat,$destinationLng'
        '&key=$apiKey';
    print('URLS$url');
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);

        if (responseBody['status'] != 'OK') {
          print('Error: ${responseBody['status']}');
          return;
        }
        if (responseBody['routes'] != null &&
            responseBody['routes'].isNotEmpty) {
          final String encodedPolyline =
          responseBody['routes'][0]['overview_polyline']['points'];
          print('encodedPolyline $encodedPolyline');
          final List<LatLng> decodedPolyline = _decodePolyline(encodedPolyline);
          print('Decoded points: $decodedPolyline');
          emit(FetchPolyLineState(polyLineSteps: decodedPolyline));
          // emit((state as OrderMapState).copyWith(
          //   polylines: {
          //     const PolylineId('route'): Polyline(
          //       polylineId: const PolylineId('route'),
          //       points: decodedPolyline,
          //       color: Colors.blue,
          //       width: 5,
          //     )},
          // ));
        }
      }
    } catch (e) {
      print('Error fetching route: $e');
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0,
        len = encoded.length;
    int lat = 0,
        lng = 0;

    while (index < len) {
      int b,
          shift = 0,
          result = 0;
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

      poly.add(LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble()));
    }
    return poly;
  }

  Future<void> _onGetJourneyDetails(
      GetJourneyDetails event, Emitter<OrderState> emit) async {
    print('event.service_booking_sno${event.service_booking_sno}');
    JourneyDetailsModel result = await homeRepo
        .getTrackOrder({"service_booking_sno": event.service_booking_sno});

    // This should now work without errors
    print('resultsss${jsonEncode(result.toJson())}');

    if (result.isSuccess) {
      if (result.json!.isNotEmpty) {
        emit(GetJourneyDetailsState(journeyDetails: result.json!.first));
      }
    }
  }
}
