import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl =
      'http://192.168.101.3:5000/api'; // Replace with actual backend URL

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/mobile-login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      final studentId = data['studentId']; // Correct field from backend
      await _saveToken(token);
      await _saveStudentId(studentId);
      return data;
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> registerStudent({
    required String studentId,
    required String fullName,
    required String username,
    required String password,
  }) async {
    final requestBody = {
      'studentId': studentId,
      'name': fullName,
      'username': username,
      'password': password,
    };

    print('Registration Request Body: $requestBody'); // Debug logging

    final response = await http.post(
      Uri.parse('$baseUrl/student/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    print('Registration Response Status: ${response.statusCode}');
    print('Registration Response Body: ${response.body}'); // Debug logging

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      // Parse validation errors
      try {
        final errorData = jsonDecode(response.body);
        if (errorData.containsKey('errors') && errorData['errors'] is Map) {
          final errors = errorData['errors'] as Map<String, dynamic>;
          if (errors.containsKey('Name') && errors['Name'] is List) {
            final nameErrors = errors['Name'] as List;
            if (nameErrors.isNotEmpty) {
              throw Exception(nameErrors[0]);
            }
          }
          if (errors.containsKey('StudentId') && errors['StudentId'] is List) {
            final studentIdErrors = errors['StudentId'] as List;
            if (studentIdErrors.isNotEmpty) {
              throw Exception(studentIdErrors[0]);
            }
          }
          if (errors.containsKey('Username') && errors['Username'] is List) {
            final usernameErrors = errors['Username'] as List;
            if (usernameErrors.isNotEmpty) {
              throw Exception(usernameErrors[0]);
            }
          }
        }
        throw Exception(errorData['message'] ?? 'Registration failed');
      } catch (e) {
        if (e is FormatException) {
          throw Exception('Registration failed: ${response.body}');
        }
        rethrow;
      }
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String identifier) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Password reset failed: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> scanAttendance(String qrCode) async {
    final studentId = await _getStudentId();
    if (studentId == null) {
      throw Exception('Student ID not found. Please log in again.');
    }

    print("StudentId being sent: $studentId");

    final response = await http.post(
      Uri.parse('$baseUrl/attendance/scan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': qrCode, 'studentId': studentId}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Scan failed: ${response.body}');
    }
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> _saveStudentId(String studentId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studentId', studentId);
  }

  static Future<String?> _getStudentId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('studentId');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('studentId');
  }
}
