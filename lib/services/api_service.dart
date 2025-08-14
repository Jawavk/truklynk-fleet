import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/config.dart';
import '../utils/helper_functions.dart';

enum HttpMethod { get, post, put, delete }

extension HttpMethodExtension on HttpMethod {
  String get value {
    switch (this) {
      case HttpMethod.get:
        return 'GET';
      case HttpMethod.post:
        return 'POST';
      case HttpMethod.put:
        return 'PUT';
      case HttpMethod.delete:
        return 'DELETE';
    }
  }
}

class ApiService {
  final String URL;
  final String HOST;
  final String API_PREFIX;

  ApiService({
    required this.URL,
    required this.HOST,
    required this.API_PREFIX,
  });

  // Function to construct the full URL dynamically with the port
  String _buildFullUrl(String port, String endpoint) {
    return '$URL$HOST:$port/$API_PREFIX$endpoint';
  }

  // Function to make HTTP requests
  Future<Map<String, dynamic>> makeRequest(
      String method,
      String port, // Add port as a parameter
      String endpoint, {
        Map<String, String>? headers,
        Map<String, dynamic>? body,
      }) async {
    final url = Uri.parse(_buildFullUrl(port, endpoint));
    info("url $url");

    // Validate HTTP method
    if (!['GET', 'POST', 'PUT', 'DELETE'].contains(method.toUpperCase())) {
      return {'success': false, 'error': 'Invalid HTTP method'};
    }

    try {
      http.Response response;
      switch (method.toUpperCase()) {
        case 'GET':
          response =
          await http.get(mapToQueryParams(url, body), headers: headers);
          break;
        case 'POST':
          response = await http.post(
            url,
            headers:
            headers ?? {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(body),
          );
          break;
        case 'PUT':
          response = await http.put(
            url,
            headers:
            headers ?? {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(body),
          );
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        default:
          return {'success': false, 'error': 'Invalid HTTP method'};
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Success
        return jsonDecode(response.body);
      } else {
        // Server error
        return {
          'success': false,
          'error': 'Failed with status code: ${response.statusCode}',
        };
      }
    } catch (e) {
      // Network or other errors
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  Uri mapToQueryParams(Uri url, Map<String, dynamic>? data) {
    final uriWithParams = data != null
        ? url.replace(
      queryParameters: data.map((key, value) => MapEntry(
        Uri.encodeComponent(key),
        Uri.encodeComponent(value.toString()),
      )),
    )
        : url;
    return uriWithParams;
  }
}