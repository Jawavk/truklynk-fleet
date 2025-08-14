part of 'delivery_bloc.dart';

abstract class DeliveryState {}

final class DeliveryInitial extends DeliveryState {}

class DeliveryLoaded extends DeliveryState {
  final List<Delivery> deliveries;
  DeliveryLoaded({required this.deliveries});
}
