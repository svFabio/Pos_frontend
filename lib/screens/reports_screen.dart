import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos_frontend/models/sales_report.dart';
import 'package:pos_frontend/services/report_service.dart';
import 'package:permission_handler/permission_handler.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ReportService _reportService = ReportService();
  
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  SalesReport? _report;
  bool _isLoading = false;
  bool _isExporting = false;

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _generateReport() async {
    setState(() { _isLoading = true; _report = null; });
    final reportData = await _reportService.getSalesReport(_startDate, _endDate);
    setState(() {
      _report = reportData;
      _isLoading = false;
    });
  }

  Future<void> _exportReport() async {
    setState(() { _isExporting = true; });

    var status = await Permission.manageExternalStorage.request();
    bool success = false;
    String message = '';

    if (status.isGranted) {
        success = await _reportService.exportSalesReport(_startDate, _endDate);
        message = success ? 'Reporte guardado en la carpeta de Descargas.' : 'Error al exportar el reporte.';
    } else {
        success = false;
        message = 'Permiso de almacenamiento denegado.';
        print(message);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
    setState(() { _isExporting = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes de Venta'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDateFilters(),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.analytics),
              label: const Text('Generar Reporte'),
              onPressed: _isLoading ? null : _generateReport,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const Divider(height: 30),
            _buildReportResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilters() {
    final formatter = DateFormat('dd/MM/yyyy');
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildDatePicker('Desde', formatter.format(_startDate), () => _selectDate(context, true)),
        _buildDatePicker('Hasta', formatter.format(_endDate), () => _selectDate(context, false)),
      ],
    );
  }

  Widget _buildDatePicker(String label, String date, VoidCallback onTap) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 10),
                Text(date),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_report == null) {
      return const Center(child: Text('Seleccione un rango de fechas y genere un reporte.'));
    }
    return Expanded(
      child: ListView(
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: _isExporting 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3,))
                : const Icon(Icons.download),
            label: const Text('Exportar a Excel'),
            onPressed: (_isLoading || _isExporting) ? null : _exportReport,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          Text('Platos más vendidos', style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          ..._report!.dishSales.map((dish) => ListTile(
            leading: const Icon(Icons.restaurant),
            title: Text(dish.dishName),
            trailing: Text('${dish.quantitySold} vendidos', style: const TextStyle(fontWeight: FontWeight.bold)),
          )),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.attach_money, color: Colors.green, size: 40),
            title: const Text('Ingresos Totales'),
            trailing: Text('Bs. ${_report!.totalRevenue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.receipt, color: Colors.blue, size: 40),
            title: const Text('Pedidos Totales'),
            trailing: Text(_report!.totalOrders.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
          ),
        ),
         Card(
          child: ListTile(
            leading: const Icon(Icons.restaurant_menu, color: Colors.orange, size: 40),
            title: const Text('Menús Completos'),
            trailing: Text(_report!.menuCompletoCount.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange)),
          ),
        ),
         Card(
          child: ListTile(
            leading: const Icon(Icons.fastfood, color: Colors.red, size: 40),
            title: const Text('Solo Segundos'),
            trailing: Text(_report!.soloSegundoCount.toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ),
      ],
    );
  }
}