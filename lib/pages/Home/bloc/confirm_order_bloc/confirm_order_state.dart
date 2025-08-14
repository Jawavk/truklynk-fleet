part of 'confirm_order_bloc.dart';

abstract class ConfirmOrderState {}

final class ConfirmOrderInitial extends ConfirmOrderState {}

final class ConfirmOrderLoaded extends ConfirmOrderState {
  final String userName;
  final String userLocation;
  final String profileImageUrl;
  final String fromAddress;
  final String toAddress;
  final String phoneNumber;
  final String pickupDateTime;
  final String defaultMessage;
  final double totalCost;
  final String deliveryAddress;

  ConfirmOrderLoaded(
      {required this.userName,
      required this.userLocation,
      required this.profileImageUrl,
      required this.fromAddress,
      required this.toAddress,
      required this.phoneNumber,
      required this.pickupDateTime,
      required this.defaultMessage,
      required this.deliveryAddress,
      required this.totalCost});
}

class ConfirmPickupSuccess extends ConfirmOrderState {
  final String message;
  ConfirmPickupSuccess(this.message);
}

class ConfirmPickupError extends ConfirmOrderState {
  final String error;
  ConfirmPickupError(this.error);
}
