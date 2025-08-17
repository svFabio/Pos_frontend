import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/models/dish.dart';
import 'package:pos_frontend/services/auth_service.dart';

class DishService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/dishes';
  final AuthService _authService = AuthService();

  // Método para OBTENER todos los platos
  Future<List<Dish>> getAllDishes() async {
    final token = await _authService.getToken();
    if (token == null) return [];

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => Dish.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener platos: $e');
      return [];
    }
  }

  // Método para CREAR un nuevo plato
  Future<Dish?> createDish({
    required String name,
    required String description,
    required double price,
    required int categoryId,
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
          'name': name,
          'description': description,
          'price': price,
          'active': true,
          'categoryId': categoryId,
        }),
      );

      if (response.statusCode == 200) {
        return Dish.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error al crear el plato: $e');
      return null;
    }
  }
}