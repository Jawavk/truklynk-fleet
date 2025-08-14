import 'dart:convert';

GetAssignBookingModel getAssignBookingModelFromJson(String str) => GetAssignBookingModel.fromJson(json.decode(str));

String getAssignBookingModelToJson(GetAssignBookingModel data) => json.encode(data.toJson());

class GetAssignBookingModel {
  List<GetAssignBooking>? json;
  bool isSuccess;

  GetAssignBookingModel({
    this.json,
    required this.isSuccess,
  });

  factory GetAssignBookingModel.fromJson(Map<String, dynamic> json) => GetAssignBookingModel(
    json: json["json"] == null ? [] : List<GetAssignBooking>.from(json["json"]!.map((x) => GetAssignBooking.fromJson(x))),
    isSuccess: json["isSuccess"],
  );

  Map<String, dynamic> toJson() => {
    "json": json == null ? [] : List<dynamic>.from(json!.map((x) => x.toJson())),
    "isSuccess": isSuccess,
  };
}

class Json {
  List<GetAssignBooking>? bookingList;

  Json({
    this.bookingList,
  });

  factory Json.fromJson(Map<String, dynamic> json) => Json(
    bookingList: json["booking_list"] == null
        ? []
        : List<GetAssignBooking>.from(json["booking_list"]!
        .map((x) => GetAssignBooking.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "booking_list": bookingList == null
        ? []
        : List<dynamic>.from(bookingList!.map((x) => x.toJson())),
  };
}

class GetAssignBooking {
 final int? user_profile_sno;
 final int? status;
 final int? serviceBookingAssignSno;
 final int? driverSno;
 final String? bookingTime;
 final int? bookingStatusCd;
 final int? bookingType;
 final String? bookingTypeName;
 final int? serviceBookingSno;
 final int? serviceProvidersSno;
 final Map<String, dynamic>? pickupLocation;
 final Map<String, dynamic>? dropLocation;
 final Map<String, dynamic>? contactInfo;
 final double? price;
 final double? distance;
 final String? typesOfGoods;
 final double? weightOfGoods;
 final String? weightType;
 final Map<String, dynamic>? media;
 final String? bookingStatusName;
 final Map<String, dynamic>? vehicleInfo;
 final Map<String, dynamic>? bookingPersonInfo;

  GetAssignBooking({
    this.user_profile_sno,
    this.status,
    this.serviceBookingAssignSno,
    this.driverSno,
    this.bookingTime,
    this.bookingStatusCd,
    this.bookingType,
    this.bookingTypeName,
    this.serviceBookingSno,
    this.serviceProvidersSno,
    this.pickupLocation,
    this.dropLocation,
    this.contactInfo,
    this.price,
    this.distance,
    this.typesOfGoods,
    this.weightOfGoods,
    this.weightType,
    this.media,
    this.bookingStatusName,
    this.vehicleInfo,
    this.bookingPersonInfo,
  });

  factory GetAssignBooking.fromJson(Map<String, dynamic> json) => GetAssignBooking(
    user_profile_sno: json["user_profile_sno"],
    status: json["status"],
    serviceBookingAssignSno: json['service_booking_assign_sno'],
    driverSno: json['driver_sno'],
    bookingTime: json['booking_time'],
    bookingStatusCd: json['booking_status_cd'],
    bookingType: json['booking_type'],
    bookingTypeName: json['booking_type_name'],
    serviceBookingSno: json['service_booking_sno'],
    serviceProvidersSno: json['service_providers_sno'],
    pickupLocation: json['pickup_location'],
    dropLocation: json['drop_location'],
    contactInfo: jsonDecode(json['contact_info']), // Parse string to JSON
    price: json['price'],
    distance: json['distance'],
    typesOfGoods: json['types_of_goods'],
    weightOfGoods: json['weight_of_goods'],
    weightType:json['weight_type_sno'],
    media: json['media'],
    bookingStatusName: json['booking_status_name'],
    vehicleInfo: json['vehicle_info'],
    bookingPersonInfo: json['booking_persion_info'],
  );

  Map<String, dynamic> toJson() => {
    "user_profile_sno": user_profile_sno,
    "status": status,
    'service_booking_assign_sno': serviceBookingAssignSno,
    'driver_sno': driverSno,
    'booking_time': bookingTime,
    'booking_status_cd': bookingStatusCd,
    'booking_type': bookingType,
    'booking_type_name': bookingTypeName,
    'service_booking_sno': serviceBookingSno,
    'service_providers_sno': serviceProvidersSno,
    'pickup_location': pickupLocation,
    'drop_location': dropLocation,
    'contact_info': contactInfo,
    'price': price,
    'distance': distance,
    'typesOfGoods': typesOfGoods,
    'weightOfGoods': weightOfGoods,
    'weightType': weightType,
    'media': media,
    'booking_status_name': bookingStatusName,
    'vehicle_info': vehicleInfo,
    'booking_persion_info': bookingPersonInfo,
  };
}

class VehicleBooking {
  final int? serviceBookingSno;
  final DateTime? bookingTime;
  final int? bookingStatusCd;
  final int? driverSno;
  final int? bookingType;
  final double? price;
  final double? distance;
  final String? notes;
  final DateTime? expiryTime;
  final String? createdOn;
  final Map<String, dynamic>? pickupLocation;
  final Map<String, dynamic>? dropLocation;
  final Map<String, dynamic>? contactInfo;
  final Map<String, dynamic>? goodsInfo;
  final Map<String, dynamic>? vehicleInfo;
  final Map<String, dynamic>? locationInfo;
  final Map<String, dynamic>? assignmentInfo;
  final Map<String, dynamic>? serviceProviderInfo;

  VehicleBooking({
     this.serviceBookingSno,
     this.bookingTime,
     this.bookingStatusCd,
     this.driverSno,
     this.bookingType,
     this.price,
     this.distance,
     this.notes,
     this.expiryTime,
     this.createdOn,
     this.pickupLocation,
     this.dropLocation,
     this.contactInfo,
     this.goodsInfo,
     this.vehicleInfo,
     this.locationInfo,
     this.assignmentInfo,
     this.serviceProviderInfo,
  });

  factory VehicleBooking.fromJson(Map<String, dynamic> json) {
    return VehicleBooking(
      serviceBookingSno: json['booking_info']['service_booking_sno'],
      bookingTime: json['booking_info']['booking_time'] != null ? DateTime.parse(json['booking_info']['booking_time']) : null,
      bookingStatusCd: json['booking_info']['booking_status_cd'],
      bookingType: json['booking_info']['booking_type'],
      price: json['booking_info']['price'].toDouble(),
      distance: json['booking_info']['distance'].toDouble(),
      notes: json['booking_info']['notes'],
      expiryTime: json['booking_info']['expiry_time'] != null ? DateTime.parse(json['booking_info']['expiry_time']) : null,
      createdOn: json['booking_info']['created_on'],
      driverSno: json['assignment_info']?['driver_sno'],
      pickupLocation: json['pickup_location'],
      dropLocation: json['drop_location'],
      contactInfo: json['contact_info'],
      goodsInfo: json['goods_info'],
      vehicleInfo: json['vehicle_info'],
      locationInfo: json['location_info'],
      assignmentInfo: json['assignment_info'],
      serviceProviderInfo: json['service_provider_info'],
    );
  }

  // Add this method to make the class serializable
  Map<String, dynamic> toJson() {
    return {
      'booking_info': {
        'service_booking_sno': serviceBookingSno,
        'booking_time': bookingTime?.toIso8601String(),
        'booking_status_cd': bookingStatusCd,
        'booking_type': bookingType,
        'price': price,
        'distance': distance,
        'notes': notes,
        'expiry_time': expiryTime?.toIso8601String(),
        'created_on': createdOn,
      },
      'pickup_location': pickupLocation,
      'drop_location': dropLocation,
      'contact_info': contactInfo,
      'goods_info': goodsInfo,
      'vehicle_info': vehicleInfo,
      'location_info': locationInfo,
      'assignment_info': assignmentInfo,
      'service_provider_info': serviceProviderInfo,
    };
  }
}
