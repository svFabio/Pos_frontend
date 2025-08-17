import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos_frontend/services/auth_service.dart';

class SettingsService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/settings';
  final AuthService _authService = AuthService();

  // Método para OBTENER los precios
  Future<Map<String, double>> getPrices() async {
    final token = await _authService.getToken();
    if (token == null) return {};

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/prices'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // Convertimos los valores a double para usarlos en Flutter
        return {
          'precio_menu_completo': (data['precio_menu_completo'] as num).toDouble(),
          'precio_solo_segundo': (data['precio_solo_segundo'] as num).toDouble(),
        };
      }
      return {};
    } catch (e) {
      print('Error al obtener precios: $e');
      return {};
    }
  }

  // Método para ACTUALIZAR los precios
  Future<bool> updatePrices(double menuCompleto, double soloSegundo) async {
    final token = await _authService.getToken();
    if (token == null) return false;

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/prices'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'precio_menu_completo': menuCompleto,
          'precio_solo_segundo': soloSegundo,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error al actualizar precios: $e');
      return false;
    }
  }
}