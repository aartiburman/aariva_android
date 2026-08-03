import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/attendance.dart';

class AttendanceService {
  static const String _baseUrl = 'https://api.gounicrew.com/api/v1';

  Future<void> _post(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    debugPrint('[ATTENDANCE] POST $uri');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      debugPrint('[ATTENDANCE] RESP ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }

      throw AttendanceApiException(
        statusCode: response.statusCode,
        message: 'Request failed: ${response.statusCode}',
      );
    } on SocketException {
      throw AttendanceApiException(statusCode: 0, message: 'Network error. Check your internet connection.');
    } catch (e) {
      if (e is AttendanceApiException) rethrow;
      throw AttendanceApiException(statusCode: 0, message: 'Request failed: $e');
    }
  }

  Future<AttendanceResponse> getAttendance({
    int page = 1,
    int limit = 10,
    String? employeeId,
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (employeeId != null && employeeId.isNotEmpty) 'employeeId': employeeId,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (status != null && status.isNotEmpty && status != 'All') 'status': status,
    };

    final uri = Uri.parse('$_baseUrl/attendance').replace(queryParameters: params);
    debugPrint('[ATTENDANCE] GET $uri');

    try {
      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      debugPrint('[ATTENDANCE] RESP ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return AttendanceResponse.fromJson(body);
      }

      throw AttendanceApiException(
        statusCode: response.statusCode,
        message: 'Failed to load attendance: ${response.statusCode}',
      );
    } on SocketException {
      throw AttendanceApiException(statusCode: 0, message: 'Network error. Check your internet connection.');
    } catch (e) {
      if (e is AttendanceApiException) rethrow;
      throw AttendanceApiException(statusCode: 0, message: 'Request failed: $e');
    }
  }

  Future<void> regularizeAttendance({
    required String attendanceId,
    required String reason,
    required String clockIn,
    required String clockOut,
  }) async {
    await _post('/attendance/regularization', {
      'attendanceId': attendanceId,
      'reason': reason,
      'clockIn': clockIn,
      'clockOut': clockOut,
    });
  }

  Future<void> exportAttendance({
    String? employeeId,
    String? startDate,
    String? endDate,
    String? status,
    String format = 'csv',
  }) async {
    final params = <String, String>{
      if (employeeId != null && employeeId.isNotEmpty) 'employeeId': employeeId,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (status != null && status.isNotEmpty && status != 'All') 'status': status,
      'format': format,
    };

    final uri = Uri.parse('$_baseUrl/attendance/export').replace(queryParameters: params);
    debugPrint('[ATTENDANCE] GET $uri');

    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 60));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw AttendanceApiException(
      statusCode: response.statusCode,
      message: 'Export failed: ${response.statusCode}',
    );
  }
}

class AttendanceApiException implements Exception {
  final int statusCode;
  final String message;

  AttendanceApiException({required this.statusCode, required this.message});

  @override
  String toString() => '[ATTENDANCE $statusCode] $message';
}
