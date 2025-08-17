class Dish {
  final int id;
  final String name;
  final String description;
  final double price;
  final bool active;
  final String categoryName;

  Dish({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.active,
    required this.categoryName,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    // Aseguramos que el precio sea un doubleincluso si viene comoint
    // Esto es util para evitar errores si el backend cambia el tipo de dato
    final priceValue = (json['price'] as num? ?? 0.0);

    return Dish(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: priceValue.toDouble(),
      active: json['active'],
      categoryName: json['categoryName'],
    );
  }
}