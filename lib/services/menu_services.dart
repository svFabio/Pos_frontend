import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/models/daily_menu.dart';
import 'package:pos_frontend/services/auth_service.dart';

class MenuService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/menus';
  final AuthService _authService = AuthService();

  Future<DailyMenu?> getMenuForToday() async {
    final String today = DateTime.now().toIso8601String().split('T').first;
    final url = Uri.parse('$_baseUrl/by-date?date=$today');

    // 1. Obtenemos el token guardado
    final String? token = await _authService.getToken();
    if (token == null) {
      print('Error: Token no encontrado.');
      return null;
    }

    try {
      // 2. Hacemos la petición AÑADIENDO LOS HEADERS
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // <-- ¡La llave que faltaba!
        },
      );

      if (response.statusCode == 200) {
        return DailyMenu.fromJson(json.decode(utf8.decode(response.bodyBytes)));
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