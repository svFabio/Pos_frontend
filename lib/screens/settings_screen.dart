import 'package:flutter/material.dart';
import 'package:pos_frontend/services/settings_services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  final _formKey = GlobalKey<FormState>();
  final _menuCompletoController = TextEditingController();
  final _soloSegundoController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    setState(() { _isLoading = true; });
    final prices = await _settingsService.getPrices();
    if (prices.isNotEmpty) {
      _menuCompletoController.text = prices['precio_menu_completo'].toString();
      _soloSegundoController.text = prices['precio_solo_segundo'].toString();
    }
    setState(() { _isLoading = false; });
  }

  Future<void> _savePrices() async {
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });
      final success = await _settingsService.updatePrices(
        double.parse(_menuCompletoController.text),
        double.parse(_soloSegundoController.text),
      );

      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Precios actualizados con éxito' : 'Error al actualizar'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Precios'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  TextFormField(
                    controller: _menuCompletoController,
                    decoration: const InputDecoration(
                      labelText: 'Precio Menú Completo (Bs.)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.restaurant_menu),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _soloSegundoController,
                    decoration: const InputDecoration(
                      labelText: 'Precio Solo Segundo (Bs.)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.fastfood),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _savePrices,
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Cambios'),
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
}