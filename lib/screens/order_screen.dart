import 'package:flutter/material.dart';
import 'package:pos_frontend/models/daily_menu.dart';
import 'package:pos_frontend/models/order_item_summary.dart';
import 'package:pos_frontend/models/order_response.dart'; // <-- Importación necesaria
import 'package:pos_frontend/screens/tickets_screen.dart'; // <-- Importación necesaria
import 'package:pos_frontend/services/order_service.dart';
import 'package:pos_frontend/services/settings_services.dart';

enum OrderType { MENU_COMPLETO, SOLO_SEGUNDO }

class OrderScreen extends StatefulWidget {
  final DailyMenu dailyMenu;
  const OrderScreen({super.key, required this.dailyMenu});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final OrderService _orderService = OrderService();
  final SettingsService _settingsService = SettingsService();

  OrderType? _selectedOrderType;
  DailyMenuDish? _selectedSopa;
  DailyMenuDish? _selectedSegundo;
  Map<String, double> _prices = {};
  bool _isLoading = true;
  final List<OrderItemSummary> _currentOrderItems = [];

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    final prices = await _settingsService.getPrices();
    setState(() {
      _prices = prices;
      _isLoading = false;
    });
  }

  void _addItemToOrder() {
    if (_selectedOrderType == null || _selectedSegundo == null) return;
    if (_selectedOrderType == OrderType.MENU_COMPLETO && _selectedSopa == null) return;

    final item = OrderItemSummary(
      type: _selectedOrderType!,
      price: _calculateItemPrice(),
      sopa: _selectedSopa,
      segundo: _selectedSegundo!,
    );

    setState(() {
      _currentOrderItems.add(item);
      _selectedSopa = null;
      _selectedSegundo = null;
    });
  }

  void _removeItemFromOrder(int index) {
    setState(() {
      _currentOrderItems.removeAt(index);
    });
  }

  // --- ESTE ES EL MÉTODO QUE CAMBIÓ ---
  Future<void> _confirmOrder() async {
    if (_currentOrderItems.isEmpty) return;
    setState(() { _isLoading = true; });

    final orderType = _currentOrderItems.first.type.name;
    final List<int> allDishIds = [];
    for (var item in _currentOrderItems) {
      if (item.sopa != null) {
        allDishIds.add(item.sopa!.id);
      }
      allDishIds.add(item.segundo.id);
    }

    // El servicio ahora devuelve un OrderResponse? en lugar de un bool
    final OrderResponse? createdOrder = await _orderService.placeOrder(
      orderType: orderType,
      dailyMenuDishIds: allDishIds,
    );

    setState(() { _isLoading = false; });

    if (mounted) {
      if (createdOrder != null) {
        // Si el pedido fue exitoso, navegamos a la pantalla del ticket
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (context) => TicketScreen(order: createdOrder),
        ));
      } else {
        // Si falló, mostramos un mensaje de error
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Error al crear el pedido'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  double _calculateItemPrice() {
    if (_selectedOrderType == OrderType.MENU_COMPLETO) return _prices['precio_menu_completo'] ?? 0.0;
    if (_selectedOrderType == OrderType.SOLO_SEGUNDO) return _prices['precio_solo_segundo'] ?? 0.0;
    return 0.0;
  }

  double _calculateTotalPrice() {
    return _currentOrderItems.fold(0.0, (sum, item) => sum + item.price);
  }

  @override
  Widget build(BuildContext context) {
    final sopasYEntradas = widget.dailyMenu.dishes.where((d) => d.categoryName == 'Sopas' || d.categoryName == 'Entradas').toList();
    final segundos = widget.dailyMenu.dishes.where((d) => d.categoryName == 'Segundos').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Nuevo Pedido')),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('1. Seleccione el tipo de pedido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildOrderTypeButton(OrderType.MENU_COMPLETO, 'Menú Completo')),
              const SizedBox(width: 10),
              Expanded(child: _buildOrderTypeButton(OrderType.SOLO_SEGUNDO, 'Solo Segundo')),
            ],
          ),
          const Divider(height: 40),

          if (_selectedOrderType != null) ...[
            const Text('2. Configure y añada platos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (_selectedOrderType == OrderType.MENU_COMPLETO) ...[
              const SizedBox(height: 10),
              const Text('Sopas / Entradas', style: TextStyle(fontWeight: FontWeight.w600)),
              _buildDishList(sopasYEntradas, true),
            ],
            const SizedBox(height: 20),
            const Text('Segundos', style: TextStyle(fontWeight: FontWeight.w600)),
            _buildDishList(segundos, false),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Añadir al Pedido'),
              onPressed: _addItemToOrder,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
            ),
            const Divider(height: 40),
          ],

          if (_currentOrderItems.isNotEmpty) ...[
            const Text('3. Resumen del Pedido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            _buildOrderSummary(),
          ]
        ],
      ),
      bottomNavigationBar: _buildSummaryAndConfirm(),
    );
  }

  Widget _buildOrderTypeButton(OrderType type, String text) {
    final isSelected = _selectedOrderType == type;
    return ElevatedButton(
      onPressed: () => setState(() { _selectedOrderType = type; }),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.deepPurple : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 20),
      ),
      child: Text(text),
    );
  }

  Widget _buildDishList(List<DailyMenuDish> dishes, bool isSopa) {
    return Column(
      children: dishes.map((dish) {
        final groupValue = isSopa ? _selectedSopa : _selectedSegundo;
        
        void handleTap() {
          setState(() {
            final isSelected = groupValue == dish;
            if (isSopa) {
              _selectedSopa = isSelected ? null : dish;
            } else {
              _selectedSegundo = isSelected ? null : dish;
            }
          });
        }

        return ListTile(
          title: Text(dish.name),
          subtitle: Text('Stock: ${dish.currentStock}'),
          leading: Radio<DailyMenuDish>(
            value: dish,
            groupValue: groupValue,
            onChanged: (value) => handleTap(),
          ),
          onTap: handleTap,
        );
      }).toList(),
    );
  }

  Widget _buildOrderSummary() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _currentOrderItems.length,
      itemBuilder: (context, index) {
        final item = _currentOrderItems[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(item.type == OrderType.MENU_COMPLETO ? 'Menú Completo' : 'Solo Segundo'),
            subtitle: Text(item.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Bs. ${item.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _removeItemFromOrder(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryAndConfirm() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('TOTAL: Bs. ${_calculateTotalPrice().toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ElevatedButton(
            onPressed: (_isLoading || _currentOrderItems.isEmpty) ? null : _confirmOrder,
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white,) : const Text('Confirmar'),
          ),
        ],
      ),
    );
  }
}