import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';
import 'package:pos_frontend/models/order_response.dart';

class TicketScreen extends StatefulWidget {
  final OrderResponse order;
  const TicketScreen({super.key, required this.order});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getBluetoothDevices();
  }

  void _getBluetoothDevices() async {
    setState(() { _isLoading = true; });
    try {
      _devices = await bluetooth.getBondedDevices();
    } catch (e) {
      print("Error obteniendo dispositivos: $e");
    }
    setState(() { _isLoading = false; });
  }

  void _connectAndPrint() async {
    if (_selectedDevice == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, seleccione una impresora')));
      return;
    }

    setState(() { _isLoading = true; });

    bool? isConnected = await bluetooth.isConnected;
    if (isConnected != true) {
      await bluetooth.connect(_selectedDevice!);
    }

    // Formateamos y enviamos los datos a la impresora
    bluetooth.printCustom("RESTAURANTE MI SABOR", 1, 1);
    bluetooth.printCustom("-------------------", 1, 1);
    bluetooth.printCustom("PEDIDO #${widget.order.id}", 2, 1);
    bluetooth.printCustom("-------------------", 1, 1);

    for (var item in widget.order.items) {
      bluetooth.printCustom("- $item", 1, 0);
    }

    bluetooth.printCustom("-------------------", 1, 1);
    bluetooth.printCustom("TIPO: ${widget.order.orderType}", 1, 0);
    bluetooth.printCustom("TOTAL: Bs. ${widget.order.totalPrice.toStringAsFixed(2)}", 2, 1);
    bluetooth.printNewLine();
    bluetooth.paperCut();

    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ticket Pedido #${widget.order.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Vista Previa del Ticket ---
            _buildTicketPreview(),
            const Divider(height: 40),

            // --- Selección de Impresora ---
            const Text('Seleccione una impresora Bluetooth:', style: TextStyle(fontWeight: FontWeight.bold)),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : DropdownButton<BluetoothDevice>(
                    hint: const Text('Impresoras disponibles'),
                    value: _selectedDevice,
                    items: _devices.map((device) => DropdownMenuItem(
                        value: device,
                        child: Text(device.name ?? 'Dispositivo desconocido'),
                    )).toList(),
                    onChanged: (device) => setState(() => _selectedDevice = device),
                    isExpanded: true,
                  ),
            const SizedBox(height: 20),

            // --- Botón de Impresión ---
            ElevatedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text('Imprimir Ticket'),
              onPressed: _isLoading ? null : _connectAndPrint,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('RESTAURANTE MI SABOR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text('PEDIDO #${widget.order.id}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          ...widget.order.items.map((item) => Text('- $item')),
          const Divider(),
          Text('TIPO: ${widget.order.orderType}'),
          Text('TOTAL: Bs. ${widget.order.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}