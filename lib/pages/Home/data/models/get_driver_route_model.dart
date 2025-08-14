import 'dart:convert';


GetDriverRouteModel getDriverRouteModelFromJson(String str) => GetDriverRouteModel.fromJson(json.decode(str));

String getDriverRouteModelToJson(GetDriverRouteModel data) => json.encode(data.toJson());


class GetDriverRouteModel {
  List<GetDriverRoute>? json;
  bool? isSuccess;

  GetDriverRouteModel({
    this.json,
    this.isSuccess,
  });

  factory GetDriverRouteModel.fromJson(Map<String, dynamic> json) => GetDriverRouteModel(
    json: json["json"] == null ? [] : List<GetDriverRoute>.from(json["json"]!.map((x) => GetDriverRoute.fromJson(x))),
    isSuccess: json["isSuccess"],
  );


  Map<String, dynamic> toJson() => {
    "json": json == null
        ? []
        : List<dynamic>.from(json!.map((x) => x.toJson())),
  };
}



class Json {
  List<GetDriverRoute>? getDriverRoute;

  Json({
    this.getDriverRoute,
  });

  factory Json.fromJson(Map<String, dynamic> json) => Json(
    getDriverRoute: json["getDriverRoute"] == null
        ? []
        : List<GetDriverRoute>.from(json["getDriverRoute"]!
        .map((x) => GetDriverRoute.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "getDriverRoute": getDriverRoute == null
        ? []
        : List<dynamic>.from(getDriverRoute!.map((x) => x.toJson())),
  };
}

class GetDriverRoute {
  int driverRouteSno;
  int serviceBookingSno;
  int vehicleSno;
  double totalKm;
  double? remainingKm;
  double? latitude;
  double? longitude;
  dynamic media;
  int status;
  String? updatedOn;
  dynamic pickupLocation;
  dynamic dropLocation;

  GetDriverRoute({
    required this.driverRouteSno,
    required this.serviceBookingSno,
    required this.vehicleSno,
    required this.totalKm,
    this.remainingKm,
    this.latitude,
    this.longitude,
    this.media,
    required this.status,
    this.updatedOn,
    this.pickupLocation,
    this.dropLocation,
  });

  factory GetDriverRoute.fromJson(Map<String, dynamic> json) => GetDriverRoute(
    driverRouteSno: json["driver_route_sno"],
    serviceBookingSno: json["serviceBookingSno"] ?? 0,
    vehicleSno: json["vehicle_sno"] ?? 0,
    totalKm: json["total_km"].toDouble() ?? 0.0,
    remainingKm: json["remaining_km"] != null ? json["remaining_km"].toDouble() : null,
    latitude: json["latitude"] != null ? json["latitude"].toDouble() : null,
    longitude: json["longitude"] != null ? json["longitude"].toDouble() : null,
    media: json["media"],
    status: json["status"] ?? 0,
    updatedOn: json["updated_on"],
    pickupLocation: json["pickup_location"],
    dropLocation: json["drop_location"],
  );

  Map<String, dynamic> toJson() => {
    "driver_route_sno": driverRouteSno,
    "serviceBookingSno": serviceBookingSno,
    "vehicle_sno": vehicleSno,
    "total_km": totalKm,
    "remaining_km": remainingKm,
    "latitude": latitude,
    "longitude": longitude,
    "media": media,
    "status": status,
    "updated_on": updatedOn,
    "pickup_location": pickupLocation, // Serialize pickup location
    "drop_location": dropLocation,
  };
}

