import 'package:shared_preferences/shared_preferences.dart';

Future<void> _saveVehicleSno(int? vehicleSno) async {
  final prefs = await SharedPreferences.getInstance();
  if (vehicleSno != null) {
    await prefs.setInt('vehicleSno', vehicleSno);
  } else {
    await prefs.remove('vehicleSno');
  }
}

Future<int?> _getCachedVehicleSno() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt('vehicleSno');
}