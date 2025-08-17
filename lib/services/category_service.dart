import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/models/category.dart';
import 'package:pos_frontend/services/auth_service.dart';

class CategoryService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/categories';
  final AuthService _authService = AuthService();

  // Método para OBTENER todas las categorías
  Future<List<Category>> getAllCategories() async {
    final token = await _authService.getToken();
    if (token == null) return [];

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => Category.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener categorías: $e');
      return [];
    }
  }
  Future<bool> toggleCategoryStatus(int categoryId) async {
  final token = await _authService.getToken();
  if (token == null) return false;

  try {
    final response = await http.put(
      Uri.parse('$_baseUrl/$categoryId/toggle'), // URL con el ID y /toggle
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200; // Si es 200, fue exitoso
  } catch (e) {
    print('Error al cambiar estado de categoría: $e');
    return false;
  }
}

  // Método para CREAR una nueva categoría
  Future<Category?> createCategory(String name) async {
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
          'active': true, // Todas las categorías se crean como activas
        }),
      );

      if (response.statusCode == 200) {
        return Category.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error al crear categoría: $e');
      return null;
    }
  }
}