abstract class AuthEvent {}

class PhoneNumberChanged extends AuthEvent {
  final String phoneNumber;
  PhoneNumberChanged({required this.phoneNumber});
}

class GenerateOTP extends AuthEvent {
  final String page;
  final String countryCode;
  final String deviceId;
  final String otpHashCode;
  final String role;
  final bool isPartner;
  GenerateOTP(
      {required this.page,
      required this.countryCode,
      required this.deviceId,
      required this.otpHashCode,
      required this.role,
      required this.isPartner});
}

class EnterOTP extends AuthEvent {
  late String otp;
  EnterOTP({required this.otp});
}

class RegisterUser extends AuthEvent {
  final String deviceId;
  final String OTP;
  RegisterUser(
      {required this.deviceId, required this.OTP});
}

class LoginUser extends AuthEvent {
  final String deviceId;
  final String OTP;
  final String deviceType; // Add this field
  LoginUser({
    required this.deviceId,
    required this.OTP,
    required this.deviceType, // Include this in the constructor
  });
}

class AddUserSno extends AuthEvent {
  int? userSno;
  AddUserSno({required this.userSno});
}
