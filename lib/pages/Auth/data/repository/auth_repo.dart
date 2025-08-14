

import '../../../../services/api_service.dart';
import '../models/auth_model.dart';

class AuthRepo {
  final ApiService apiService;

  AuthRepo({
    required this.apiService,
  });

  Future<AuthModel> getOTP(String port, Map<String, dynamic> data) async {
    print('data$data');
    return AuthModel.fromJson(await apiService
        .makeRequest(HttpMethod.post.value, port, 'users/verify', body: data));
  }

  Future<AuthModel> loginUser(String port, Map<String, dynamic> data) async {
    return AuthModel.fromJson(await apiService
        .makeRequest(HttpMethod.post.value, port, 'users/login', body: data));
  }

  Future<AuthModel> createUser(String port, Map<String, dynamic> data) async {
    return AuthModel.fromJson(await apiService
        .makeRequest(HttpMethod.post.value, port, 'users/create', body: data));
  }
}
