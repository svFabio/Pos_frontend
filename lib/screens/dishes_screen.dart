import 'package:flutter/material.dart';
import 'package:pos_frontend/models/category.dart';
import 'package:pos_frontend/models/dish.dart';
import 'package:pos_frontend/services/category_service.dart';
import 'package:pos_frontend/services/dish_service.dart';

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key});

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  final DishService _dishService = DishService();
  late Future<List<Dish>> _dishesFuture;

  @override
  void initState() {
    super.initState();
    _refreshDishes();
  }

  void _refreshDishes() {
    setState(() {
      _dishesFuture = _dishService.getAllDishes();
    });
  }

  void _showAddDishDialog() {
    // Controladores para los campos del formulario
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();

    // Variable para guardar la categoría seleccionada en el dropdown
    Category? selectedCategory;
    // Servicio para obtener la lista de categorías
    final CategoryService categoryService = CategoryService();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nuevo Plato'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  TextFormField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  // --- El Menú Desplegable (Dropdown) ---
                  FutureBuilder<List<Category>>(
                    future: categoryService.getAllCategories(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }
                      final categories = snapshot.data!;
                      return DropdownButtonFormField<Category>(
                        hint: const Text("Selecciona una categoría"),
                        items: categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          selectedCategory = value;
                        },
                        validator: (value) => value == null ? 'Campo requerido' : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final newDish = await _dishService.createDish(
                    name: nameController.text,
                    description: descriptionController.text,
                    price: double.parse(priceController.text),
                    categoryId: selectedCategory!.id,
                  );
                  if (newDish != null) {
                    _refreshDishes(); // Refresca la lista de platos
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
        title: const Text('Gestionar Platos'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Dish>>(
        future: _dishesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay platos creados.'));
          } else {
            final dishes = snapshot.data!;
            return ListView.builder(
              itemCount: dishes.length,
              itemBuilder: (context, index) {
                final dish = dishes[index];
                return ListTile(
                  title: Text(dish.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(dish.categoryName),
                  trailing: Text('Bs. ${dish.price.toStringAsFixed(2)}'),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDishDialog,
        tooltip: 'Añadir Plato',
        child: const Icon(Icons.add),
      ),
    );
  }
}