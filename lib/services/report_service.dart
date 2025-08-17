import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos_frontend/models/sales_report.dart';
import 'package:pos_frontend/services/auth_service.dart';

class ReportService {
  final String _baseUrl = 'http://10.0.2.2:8080/api/reports';
  final AuthService _authService = AuthService();

  /// Obtiene los datos del reporte en formato JSON para mostrar en la app.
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

  /// Descarga el reporte en formato Excel y lo guarda en el dispositivo.
  Future<bool> exportSalesReport(DateTime startDate, DateTime endDate) async {
    // 1. Pedir permisos de almacenamiento
    var status = await Permission.storage.request();
    if (!status.isGranted) {
      print("Permiso de almacenamiento denegado.");
      return false;
    }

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
        // --- ESTA ES LA PARTE CORREGIDA ---
        // 2. Usamos el método moderno para obtener el directorio de almacenamiento externo
        final directory = await getExternalStorageDirectory();
        if (directory == null) {
          print("No se pudo acceder al almacenamiento externo.");
          return false;
        }
        
        // Construimos la ruta a la carpeta de Descargas (Download)
        final downloadsPath = '${directory.path}/Download';
        final downloadsDir = Directory(downloadsPath);
        // Creamos la carpeta si no existe
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }
        
        final filePath = '$downloadsPath/Reporte_Ventas_${formatter.format(startDate)}_a_${formatter.format(endDate)}.xlsx';
        
        // 3. Guardar el archivo
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        
        // 4. Abrir el archivo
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