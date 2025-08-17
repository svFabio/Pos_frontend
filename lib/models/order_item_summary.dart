import 'package:pos_frontend/models/daily_menu.dart';
import 'package:pos_frontend/screens/order_screen.dart'; // Asegúrate que esta ruta sea correcta

class OrderItemSummary {
  final OrderType type;
  final double price;
  final DailyMenuDish? sopa;
  final DailyMenuDish segundo;

  OrderItemSummary({
    required this.type,
    required this.price,
    this.sopa,
    required this.segundo,
  });

  String get description {
    if (type == OrderType.MENU_COMPLETO) {
      return '${sopa!.name} + ${segundo.name}';
    }
    return segundo.name;
  }
}