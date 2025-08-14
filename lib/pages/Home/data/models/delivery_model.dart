class Delivery {
  final String timeAgo;
  final int distance;
  final String pickupCity;
  final String deliveryCity;
  final String pickupDate;
  final String deliveryDate;
  final String category;
  final int weight;
  final String orderStatus;

  Delivery({
    required this.timeAgo,
    required this.distance,
    required this.pickupCity,
    required this.deliveryCity,
    required this.pickupDate,
    required this.deliveryDate,
    required this.category,
    required this.weight,
    required this.orderStatus,
  });
}
