import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Replace with your local machine's IP or production server URL. 
  // For Android emulator testing local API, use http://10.0.2.2:3000
  // For iOS simulator, use http://localhost:3000
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static Future<Map<String, dynamic>> login(String mobileNumber, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': mobileNumber, // Backend expects 'userId'
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // Save the token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', data['token']);
        
        // Optionally save user data
        await prefs.setString('user_name', data['user']['name']);
        await prefs.setString('user_role', data['user']['role']);
        
        return {'success': true, 'message': 'Login successful'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_name');
    await prefs.remove('user_role');
  }

  // Helper method to make authenticated requests
  static Future<http.Response> get(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';

    return await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';

    return await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
  }

  static Future<List<dynamic>> getComplaints() async {
    try {
      final response = await get('/complaints');
      print('GET /complaints Response Status: ${response.statusCode}');
      print('GET /complaints Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] as List<dynamic>;
        }
      }
      return [];
    } catch (e) {
      print('Error fetching complaints: $e');
      return [];
    }
  }

  static Future<bool> updateComplaintStatus(String id, String status) async {
    try {
      final response = await put('/complaints/$id', {'status': status});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error updating complaint status: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getComplaintDetails(String id) async {
    try {
      final response = await get('/complaints/$id');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] as Map<String, dynamic>;
        }
      }
      return null;
    } catch (e) {
      print('Error fetching complaint details: $e');
      return null;
    }
  }

  static Future<bool> assignComplaint(String id, String userId) async {
    try {
      final response = await put('/complaints/$id', {'assignedTo': userId});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error assigning complaint: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getServiceUsers() async {
    try {
      // Use query params to fetch only Service Vendor or Service User role
      // In ProCRM it might be 'Service User'
      final response = await get('/users?role=Service User');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'] as List<dynamic>;
        }
      }
      return [];
    } catch (e) {
      print('Error fetching service users: $e');
      return [];
    }
  }
}
