// lib/pages/Home/data/models/stepper_model.dart

class StepperModel {
  final String status;
  final String createdOn;
  final String icon;
  final int activeIndex;

  StepperModel({
    required this.status,
    required this.createdOn,
    required this.icon,
    required this.activeIndex,
  });

  factory StepperModel.fromJson(Map<String, dynamic> json) {
    return StepperModel(
      status: json['status'],
      createdOn: json['createdOn'],
      icon: json['icon'],
      activeIndex: json['activeIndex'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'createdOn': createdOn,
      'icon': icon,
      'activeIndex': activeIndex,
    };
  }
}