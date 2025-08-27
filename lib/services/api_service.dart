import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';

class ApiService {
  static const String baseUrl = 'https://a2b.runasp.net';

  // Get token for headers
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  /// 1. Get all orders
  static Future<List<Order>> getOrders() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/courier/api/CourierOrders/CourierOrders'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Order.fromJson(json)).toList();
    } else if (response.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Failed to load orders: ${response.statusCode}');
    }
  }

  /// 2. Get details of a specific order
  static Future<Order> getOrderDetails(int orderId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/courier/api/CourierOrders/OrderDetails?id=$orderId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return Order.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Order not found');
    } else if (response.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Failed to load order details: ${response.statusCode}');
    }
  }

  /// 3. Mark order as picked
  static Future<bool> markOrderPicked(int orderId) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/courier/api/CourierOrders/OrderPicked?id=$orderId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return true;
    } else if (response.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Failed to mark order as picked: ${response.statusCode}');
    }
  }

  /// 4. Mark order as dropped
  static Future<bool> markOrderDropped({
    required int id,
    required double collectedAmount,
    required int paymentId,
  }) async {
    final headers = await _getHeaders();
    final body = json.encode({
      'id': id,
      'collectedAmount': collectedAmount,
      'paymentId': paymentId,
    });

    final response = await http.put(
      Uri.parse('$baseUrl/courier/api/CourierOrders/OrderDropped'),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      return true;
    } else if (response.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    } else {
      throw Exception('Failed to mark order as dropped: ${response.statusCode}');
    }
  }
}
