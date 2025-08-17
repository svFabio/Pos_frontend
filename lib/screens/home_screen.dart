import 'package:flutter/material.dart';
import 'package:pos_frontend/models/daily_menu.dart';
import 'package:pos_frontend/screens/order_screen.dart';
import 'package:pos_frontend/screens/orders_history_screen.dart';
import 'package:pos_frontend/services/menu_services.dart';
import 'package:pos_frontend/widgets/drawer_menu.dart'; // Crearemos este widget

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MenuService _menuService = MenuService();
  bool _isLoading = false;

  // Esta función ahora se encarga de iniciar el proceso de un nuevo pedido
  void _startNewOrder() async {
    setState(() { _isLoading = true; });

    final DailyMenu? menu = await _menuService.getMenuForToday();

    setState(() { _isLoading = false; });

    if (!mounted) return;

    if (menu != null && menu.dishes.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => OrderScreen(dailyMenu: menu)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay un menú configurado para el día de hoy.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Pedidos'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      drawer: const DrawerMenu(), // Usamos un Drawer reutilizable
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Botón para Registrar Pedido ---
                  _buildDashboardButton(
                    icon: Icons.add_shopping_cart,
                    label: 'Registrar Nuevo Pedido',
                    onPressed: _startNewOrder,
                  ),
                  const SizedBox(height: 16),
                  // --- Botón para Ver Historial ---
                  _buildDashboardButton(
                    icon: Icons.history,
                    label: 'Ver Pedidos del Día',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrdersHistoryScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  // Widget para construir los botones del dashboard y mantener el código limpio
  Widget _buildDashboardButton({required IconData icon, required String label, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 28),
      label: Text(label),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}