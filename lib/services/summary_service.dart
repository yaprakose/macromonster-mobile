import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_summary.dart';
import 'api_service.dart';

class SummaryResult {
  const SummaryResult({
    required this.success,
    required this.message,
    this.profileMissing = false,
    this.summary,
  });

  final bool success;
  final String message;
  final bool profileMissing;
  final DailySummary? summary;
}

class SummaryService {
  Future<SummaryResult> getTodaySummary() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(ApiService.tokenKey);

    if (token == null || token.isEmpty) {
      return const SummaryResult(
        success: false,
        message: 'Please login again.',
      );
    }

    final url = Uri.parse('${ApiService.baseUrl}/daily-summary/today');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return SummaryResult(
          success: true,
          message: 'Summary loaded.',
          summary: DailySummary.fromJson(data),
        );
      }

      if (response.statusCode == 404 && _isProfileMissing(response.body)) {
        return const SummaryResult(
          success: false,
          profileMissing: true,
          message: 'Profile setup is required.',
        );
      }

      return SummaryResult(
        success: false,
        message: _readErrorMessage(response.body),
      );
    } catch (error) {
      return SummaryResult(
        success: false,
        message: 'Could not load daily summary: $error',
      );
    }
  }

  String _readErrorMessage(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      final detail = data['detail'];
      if (detail is String) return detail;
    } catch (_) {
      // Use the fallback below when the backend does not return JSON.
    }

    return 'Could not load daily summary.';
  }

  bool _isProfileMissing(String responseBody) {
    try {
      final data = jsonDecode(responseBody);
      return data['detail'] == 'Profile not found';
    } catch (_) {
      return false;
    }
  }
}
