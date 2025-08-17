import 'package:flutter/material.dart';
import 'package:pos_frontend/models/category.dart';
import 'package:pos_frontend/services/category_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final CategoryService _categoryService = CategoryService();
  late Future<List<Category>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _refreshCategories();
  }

  void _refreshCategories() {
    setState(() {
      _categoriesFuture = _categoryService.getAllCategories();
    });
  }

  // Muestra un diálogo para que el usuario escriba el nombre de la nueva categoría
  void _showAddCategoryDialog() {
    final TextEditingController nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nueva Categoría'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: "Nombre de la categoría"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final newCategory = await _categoryService.createCategory(nameController.text);
                  if (newCategory != null) {
                    _refreshCategories(); // Refresca la lista para mostrar la nueva categoría
                  }
                  if (mounted) Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Categorías'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Category>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay categorías creadas.'));
          } else {
            final categories = snapshot.data!;
            return ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.name),
                  trailing: Icon(
                    category.active ? Icons.check_circle : Icons.cancel,
                    color: category.active ? Colors.green : Colors.red,
                  ),
                  onTap: () async {
                  bool success = await _categoryService.toggleCategoryStatus(category.id);
                  if (success) {
                    _refreshCategories(); // Si fue exitoso, refrescamos la lista
                  }
                 },
              );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        tooltip: 'Añadir Categoría',
        child: const Icon(Icons.add),
      ),
    );
  }
}