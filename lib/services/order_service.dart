import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/models/order_history.dart';
import 'package:pos_frontend/services/auth_service.dart';
import 'package:pos_frontend/models/order_response.dart';

class OrderService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/orders';
  final AuthService _authService = AuthService();
  
  // -
  Future<OrderResponse?> placeOrder({
    required String orderType,
    required List<int> dailyMenuDishIds,
  }) async {
    final token = await _authService.getToken();
    if (token == null) return null;

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'orderType': orderType,
          'dailyMenuDishIds': dailyMenuDishIds,
        }),
      );

      if (response.statusCode == 201) {
        // Si el pedido se creó, decodificamos la respuesta y la devolvemos
        return OrderResponse.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      }
      return null; // Si falla, devolvemos null
    } catch (e) {
      print('Error al registrar el pedido: $e');
      return null;
    }
  }
  

  // El método para obtener el historial no cambia
  Future<List<OrderHistory>> getOrderHistory() async {
    final token = await _authService.getToken();
    if (token == null) return [];

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(utf8.decode(response.bodyBytes));
        return body.map((dynamic item) => OrderHistory.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener historial de pedidos: $e');
      return [];
    }
  }
}