import 'package:bloc/bloc.dart';
part 'confirm_order_event.dart';
part 'confirm_order_state.dart';

class ConfirmOrderBloc extends Bloc<ConfirmOrderEvent, ConfirmOrderState> {
  ConfirmOrderBloc() : super(ConfirmOrderInitial()) {
    on<LoadConfirmOrder>((event, emit) async {
      try {
        emit(ConfirmOrderLoaded(
            userName: "Abcdefghijk",
            userLocation: "Chennai",
            profileImageUrl:
                "https://plus.unsplash.com/premium_photo-1689568126014-06fea9d5d341?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8cHJvZmlsZXxlbnwwfHwwfHx8MA%3D%3D",
            fromAddress: "Andheri West",
            toAddress: "Delhi",
            deliveryAddress: "Push puttichai",
            phoneNumber: "98765432111",
            pickupDateTime: "8th June, 12 pm",
            defaultMessage:
                "Hopefully you will deliver to the delivery location on time and safely.",
            totalCost: 12400.00));
      } catch (e) {
        emit(ConfirmPickupError("Failed to load Order Details $e"));
      }
    });

    on<PickOrderEvent>((event, emit) async {});
  }
}
