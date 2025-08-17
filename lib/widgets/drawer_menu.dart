import 'package:flutter/material.dart';
import 'package:pos_frontend/screens/categories_screen.dart';
import 'package:pos_frontend/screens/dishes_screen.dart';
import 'package:pos_frontend/screens/login_screen.dart';
import 'package:pos_frontend/screens/orders_history_screen.dart';
import 'package:pos_frontend/screens/reports_screen.dart'; // <-- LA LÍNEA QUE FALTABA
import 'package:pos_frontend/screens/settings_screen.dart';
import 'package:pos_frontend/services/auth_service.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepPurple),
            child: Text('Administración', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Reportes de Venta'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen()));
            },
          ),

          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial de Pedidos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersHistoryScreen()));
            },
          ),
          
          const Divider(), // Separador visual

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración de Precios'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Gestionar Categorías'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoriesScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Gestionar Platos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DishesScreen()));
            },
          ),
          
          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar Sesión'),
            onTap: () async {
              await authService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}