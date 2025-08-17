class DailyMenu {
  final int id;
  final String menuDate;
  final List<DailyMenuDish> dishes;

  DailyMenu({required this.id, required this.menuDate, required this.dishes});

  factory DailyMenu.fromJson(Map<String, dynamic> json) {
    var dishList = json['dishes'] as List;
    List<DailyMenuDish> dishes = dishList.map((i) => DailyMenuDish.fromJson(i)).toList();
    return DailyMenu(id: json['id'], menuDate: json['menuDate'], dishes: dishes);
  }
}

class DailyMenuDish {
  final int id;
  final String name;
  final int currentStock;
  final double price;
  final String categoryName; // <-- CAMPO AÑADIDO

  DailyMenuDish({
    required this.id,
    required this.name,
    required this.currentStock,
    required this.price,
    required this.categoryName, // <-- CAMPO AÑADIDO
  });

  factory DailyMenuDish.fromJson(Map<String, dynamic> json) {
    final priceValue = (json['price'] as num? ?? 0.0);
    return DailyMenuDish(
      id: json['id'],
      name: json['dishName'],
      currentStock: json['currentStock'],
      price: priceValue.toDouble(),
      categoryName: json['categoryName'] ?? 'Sin Categoría', // <-- CAMPO AÑADIDO
    );
  }

}