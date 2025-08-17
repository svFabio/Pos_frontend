import 'package:flutter/material.dart';
import 'package:pos_frontend/screens/home_screen.dart';
import 'package:pos_frontend/screens/login_screen.dart';
import 'package:pos_frontend/services/auth_service.dart';

// El método main ahora es 'async' para poder usar 'await'
void main() async {
  // Necesario para asegurar que los servicios de Flutter estén listos antes de usar 'await'
  WidgetsFlutterBinding.ensureInitialized();

  final AuthService authService = AuthService();
  // Leemos si existe un token guardado
  final String? token = await authService.getToken();

  // Pasamos el resultado (si está logueado o no) a nuestra aplicación principal
  runApp(MyApp(isLoggedIn: token != null));
}
// COMENT
class MyApp extends StatelessWidget {
  // Nueva variable para saber el estado de la sesión
  final bool isLoggedIn;

  // Constructor que recibe el estado de la sesión
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurante POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Decidimos qué pantalla mostrar basándonos en si la sesión está iniciada
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}