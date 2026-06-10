import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiResponse {
  const ApiResponse({required this.success, required this.message});

  final bool success;
  final String message;
}

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  static const String tokenKey = 'access_token';

  Future<ApiResponse> register({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return const ApiResponse(
          success: true,
          message: 'Account created successfully.',
        );
      }

      return ApiResponse(
        success: false,
        message: _readErrorMessage(response.body),
      );
    } catch (error) {
      return ApiResponse(
        success: false,
        message: 'Could not connect to the backend: $error',
      );
    }
  }

  Future<ApiResponse> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'];

        if (token is! String || token.isEmpty) {
          return const ApiResponse(
            success: false,
            message: 'Login failed. Token was not returned.',
          );
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, token);

        return const ApiResponse(success: true, message: 'Login successful.');
      }

      return ApiResponse(
        success: false,
        message: _readErrorMessage(response.body, fallback: 'Login failed.'),
      );
    } catch (error) {
      return ApiResponse(
        success: false,
        message: 'Could not connect to the backend: $error',
      );
    }
  }

  Future<ApiResponse> createProfile({
    required int age,
    required double heightCm,
    required double weightKg,
    required String gender,
    required String goalType,
    required String activityLevel,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);

    if (token == null || token.isEmpty) {
      return const ApiResponse(success: false, message: 'Please login again.');
    }

    final url = Uri.parse('$baseUrl/profile');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'age': age,
          'height_cm': heightCm,
          'weight_kg': weightKg,
          'gender': gender,
          'goal_type': goalType,
          'activity_level': activityLevel,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return const ApiResponse(
          success: true,
          message: 'Profile saved successfully.',
        );
      }

      return ApiResponse(
        success: false,
        message: _readErrorMessage(
          response.body,
          fallback: 'Profile setup failed.',
        ),
      );
    } catch (error) {
      return ApiResponse(
        success: false,
        message: 'Could not connect to the backend: $error',
      );
    }
  }

  String _readErrorMessage(
    String responseBody, {
    String fallback = 'Registration failed. Please try again.',
  }) {
    try {
      final data = jsonDecode(responseBody);
      final detail = data['detail'];

      if (detail is String) {
        return detail;
      }

      if (detail is List && detail.isNotEmpty) {
        final firstError = detail.first;
        if (firstError is Map && firstError['msg'] is String) {
          return firstError['msg'] as String;
        }
      }
    } catch (_) {
      // If the backend does not return JSON, use a generic message below.
    }

    return fallback;
  }
}
