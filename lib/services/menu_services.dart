// lib/services/menu_services.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/models/daily_menu.dart';
import 'package:pos_frontend/services/auth_service.dart';

class MenuService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/menus';
  final AuthService _authService = AuthService();

  Future<DailyMenu?> getMenuForToday() async {
    // Obtenemos la fecha de hoy en formato YYYY-MM-DD
    final String today = DateTime.now().toIso8601String().split('T').first;
    final url = Uri.parse('$_baseUrl/by-date?date=$today');

    // Obtenemos el token guardado para autenticar la petición
    final String? token = await _authService.getToken();
    if (token == null) {
      print('Error: Token no encontrado. El usuario no está autenticado.');
      return null;
    }

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ¡Usamos el token aquí!
        },
      );

      if (response.statusCode == 200) {
        // Decodificamos el cuerpo de la respuesta usando nuestro modelo
        return DailyMenu.fromJson(json.decode(response.body));
      } else {
        print('Error al obtener el menú: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error de conexión al obtener el menú: $e');
      return null;
    }
  }
}