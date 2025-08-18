// lib/services/report_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pos_frontend/models/sales_report.dart';
import 'package:pos_frontend/services/auth_service.dart';

class ReportService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/reports';
  final AuthService _authService = AuthService();

  // Esta función no se toca, está bien
  Future<SalesReport?> getSalesReport(DateTime startDate, DateTime endDate) async {
    final token = await _authService.getToken();
    if (token == null) return null;
    final formatter = DateFormat('yyyy-MM-dd');
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/sales'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'startDate': formatter.format(startDate),
          'endDate': formatter.format(endDate),
        }),
      );
      if (response.statusCode == 200) {
        return SalesReport.fromJson(json.decode(utf8.decode(response.bodyBytes)));
      }
      return null;
    } catch (e) {
      print('Error al generar el reporte: $e');
      return null;
    }
  }

  // ESTA ES LA VERSIÓN BUENA que vamos a restaurar
  Future<bool> exportSalesReport(DateTime startDate, DateTime endDate) async {
    final token = await _authService.getToken();
    if (token == null) return false;

    final formatter = DateFormat('yyyy-MM-dd');

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/sales/export'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'startDate': formatter.format(startDate),
          'endDate': formatter.format(endDate),
        }),
      );

      if (response.statusCode == 200) {
        final directory = await getDownloadsDirectory();
        if (directory == null) return false;
        
        final fileName = 'Reporte_Ventas_${formatter.format(startDate)}_a_${formatter.format(endDate)}.xlsx';
        final filePath = '${directory.path}/$fileName';
        
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        print('Archivo guardado en: $filePath');

        OpenFilex.open(filePath);
        
        return true;
      }
      return false;
    } catch (e) {
      print('Error al exportar a Excel: $e');
      return false;
    }
  }
}