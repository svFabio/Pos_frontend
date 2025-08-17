import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // <-- Importante que esta línea esté

class AuthService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/auth';
  static const String _tokenKey = 'jwt_token';

  // MÉTODO DE LOGIN (sin cambios)
  Future<String?> login(String username, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['jwt'];
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // --- ASEGÚRATE DE QUE ESTOS MÉTODOS ESTÉN AQUÍ ---

  // Guardar el token en el almacenamiento
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Leer el token del almacenamiento
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Borrar el token (para cerrar sesión)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}