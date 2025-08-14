import 'package:bloc/bloc.dart';

import '../../data/models/delivery_model.dart';
part 'delivery_event.dart';
part 'delivery_state.dart';

class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {

  DeliveryBloc() : super(DeliveryInitial()) {
    on<LoadDeliveryData>((event, emit) {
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
      emit(DeliveryLoaded(deliveries: deliveries));
    });
  }
}
