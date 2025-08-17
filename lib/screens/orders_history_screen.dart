import 'package:flutter/material.dart';
import 'package:pos_frontend/models/order_history.dart';
import 'package:pos_frontend/services/order_service.dart';

class OrdersHistoryScreen extends StatefulWidget {
  const OrdersHistoryScreen({super.key});

  @override
  State<OrdersHistoryScreen> createState() => _OrdersHistoryScreenState();
}

class _OrdersHistoryScreenState extends State<OrdersHistoryScreen> {
  final OrderService _orderService = OrderService();
  late Future<List<OrderHistory>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _orderService.getOrderHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Pedidos'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<OrderHistory>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar el historial.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay pedidos registrados.'));
          } else {
            final orders = snapshot.data!;
            return ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                // Creamos una lista de los nombres de los platos para mostrarla
                final itemsText = order.items.map((item) => item.dishName).join(', ');

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text('Pedido #${order.id} - Bs. ${order.totalPrice.toStringAsFixed(2)}'),
                    subtitle: Text('Usuario: ${order.userName}\nPlatos: $itemsText'),
                    trailing: Text(order.orderTimestamp.split('T')[0]), // Mostramos solo la fecha
                    isThreeLine: true,
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}