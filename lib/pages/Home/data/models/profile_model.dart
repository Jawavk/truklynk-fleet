// First, define the Media class
class Media {
  final String azureId;
  final int mediaSno;
  final String mediaUrl;
  final int mediaSize;
  final String mediaType;
  final bool isUploaded;
  final String contentType;
  final String? thumbnailUrl;
  final int mediaDetailSno;
  final String? mediaDetailDescription;

  Media({
    required this.azureId,
    required this.mediaSno,
    required this.mediaUrl,
    required this.mediaSize,
    required this.mediaType,
    required this.isUploaded,
    required this.contentType,
    this.thumbnailUrl,
    required this.mediaDetailSno,
    this.mediaDetailDescription,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      azureId: json['azureId'] as String,
      mediaSno: json['mediaSno'] as int,
      mediaUrl: json['mediaUrl'] as String,
      mediaSize: json['mediaSize'] as int,
      mediaType: json['mediaType'] as String,
      isUploaded: json['isUploaded'] as bool,
      contentType: json['contentType'] as String,
      thumbnailUrl: json['thumbnailUrl'],
      mediaDetailSno: json['mediaDetailSno'] as int,
      mediaDetailDescription: json['mediaDetailDescription'],
    );
  }

  // Add toJson() method for JSON encoding
  Map<String, dynamic> toJson() {
    return {
      'azureId': azureId,
      'mediaSno': mediaSno,
      'mediaUrl': mediaUrl,
      'mediaSize': mediaSize,
      'mediaType': mediaType,
      'isUploaded': isUploaded,
      'contentType': contentType,
      'thumbnailUrl': thumbnailUrl,
      'mediaDetailSno': mediaDetailSno,
      'mediaDetailDescription': mediaDetailDescription,
    };
  }
}

class VehicleData {
  final double? lat;
  final double? lng;
  final String? rto;
  final List<Media> media;
  final String? state;
  final int? status;
  final int? documents;
  final String updatedOn;
  final int vehicleSno;
  final String vehicleName;
  final String? vehicleModel; // Made nullable to handle null
  final String vehicleNumber;
  final int subCategorySno;
  final int serviceProviderSno;

  VehicleData({
    this.lat,
    this.lng,
    this.rto,
    required this.media,
    this.state,
    this.status,
    this.documents,
    required this.updatedOn,
    required this.vehicleSno,
    required this.vehicleName,
    this.vehicleModel, // Nullable
    required this.vehicleNumber,
    required this.subCategorySno,
    required this.serviceProviderSno,
  });

  factory VehicleData.fromJson(Map<String, dynamic> json) {
    return VehicleData(
      lat: _parseNullableDouble(json['lat']),
      lng: _parseNullableDouble(json['lng']),
      rto: json['rto'] as String?,
      media: json['media'] != null
          ? (json['media'] as List).map((e) => Media.fromJson(e as Map<String, dynamic>)).toList()
          : <Media>[],
      state: json['state'] as String?,
      status: json['status'] as int?,
      documents: json['documents'] as int?, // Already nullable
      updatedOn: json['updated_on'] as String? ?? '', // Fallback to empty string
      vehicleSno: json['vehicle_sno'] as int? ?? 0, // Fallback to 0
      vehicleName: json['vehicle_name'] as String? ?? 'Unknown', // Fallback
      vehicleModel: json['vehicle_model'] as String?, // Allow null
      vehicleNumber: json['vehicle_number'] as String? ?? 'Unknown', // Fallback
      subCategorySno: json['sub_category_sno'] as int? ?? 0, // Fallback
      serviceProviderSno: json['service_provider_sno'] as int? ?? 0, // Fallback
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'rto': rto,
      'media': media.map((e) => e.toJson()).toList(),
      'state': state,
      'status': status,
      'documents': documents,
      'updated_on': updatedOn,
      'vehicle_sno': vehicleSno,
      'vehicle_name': vehicleName,
      'vehicle_model': vehicleModel,
      'vehicle_number': vehicleNumber,
      'sub_category_sno': subCategorySno,
      'service_provider_sno': serviceProviderSno,
    };
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;

    try {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        String cleanValue = value.trim();
        return cleanValue.isEmpty ? null : double.parse(cleanValue);
      }
    } catch (e) {
      print('Error parsing double: $value');
      return null;
    }

    return null;
  }

  @override
  String toString() {
    return 'VehicleData(lat: $lat, lng: $lng, rto: $rto, media: $media, state: $state, '
        'status: $status, documents: $documents, updatedOn: $updatedOn, '
        'vehicleSno: $vehicleSno, vehicleName: $vehicleName, vehicleModel: $vehicleModel, '
        'vehicleNumber: $vehicleNumber, subCategorySno: $subCategorySno, '
        'serviceProviderSno: $serviceProviderSno)';
  }
}
