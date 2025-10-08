import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.4:8000/api/";

  // Signup
  static Future<Map<String, dynamic>> signup(String username, String email, String password) async {
    final res = await http.post(
      Uri.parse("${baseUrl}signup/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );
    if (res.statusCode != 201) throw Exception("Signup failed");
    return json.decode(res.body);
  }

  // Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(
      Uri.parse("${baseUrl}login/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"username": username, "password": password}),
    );
    if (res.statusCode != 200) throw Exception("Login failed");

    final data = json.decode(res.body);

    // Save tokens
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("access", data['access']);
    await prefs.setString("refresh", data['refresh']);

    return data;
  }

  // Get profile
  static Future<Map<String, dynamic>> getProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("access");

    if (token == null) throw Exception("No token found");

    final res = await http.get(
      Uri.parse("${baseUrl}profile/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) throw Exception("Failed to load profile");

    return json.decode(res.body);
  }

  // Logout
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("access");
    await prefs.remove("refresh");
  }
  // Carbon Footprint POST
  static Future<Map<String, dynamic>> getCarbonFootprint(
    List<Map<String, dynamic>> orders,
  ) async {
    final res = await http.post(
      Uri.parse("${baseUrl}carbon-footprint/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"orders": orders}),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load Carbon Footprint');
    }

    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> getPredictETA(
    List<Map<String, dynamic>> orders,
  ) async {
    final res = await http.post(
      Uri.parse("${baseUrl}predict-eta/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"orders": orders}),
    );

    if (res.statusCode != 200) throw Exception('Failed to load ETA');
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> getTrackOrders(
    List<String> orderIds,
  ) async {
    final query = orderIds.map((id) => "order_ids=$id").join("&");
    final res = await http.get(Uri.parse("${baseUrl}track-orders/?$query"));

    if (res.statusCode != 200) throw Exception('Failed to load Track Orders');

    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> getSystemInsights() async {
    final res = await http.get(Uri.parse("${baseUrl}system-insights-page/"));

    if (res.statusCode != 200) {
      throw Exception('Failed to load System Insights: ${res.statusCode}');
    }

    try {
      final data = json.decode(res.body);
      if (data["success"] == true) {
        return data["insights"];
      } else {
        throw Exception("API returned error: ${data.toString()}");
      }
    } catch (e) {
      throw Exception("Invalid JSON: ${res.body}");
    }
  }

  static Future<List> searchRoutes(String query) async {
    final url = Uri.parse(
      "${baseUrl}route-search/?q=${Uri.encodeQueryComponent(query)}",
    );

    final res = await http.get(url);

    print("Response status: ${res.statusCode}");
    print("Response body: ${res.body}");

    if (res.statusCode != 200) {
      throw Exception('Failed to load Routes, status: ${res.statusCode}');
    }

    try {
      final data = json.decode(res.body);
      if (data["results"] is List) {
        return List<Map<String, dynamic>>.from(data["results"]);
      } else {
        return [];
      }
    } catch (e) {
      throw Exception("Failed to parse JSON: $e");
    }
  }
}
