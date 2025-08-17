class SalesReport {
  final double totalRevenue;
  final int totalOrders;
  final int menuCompletoCount;
  final int soloSegundoCount;
  final List<DishSale> dishSales;

  SalesReport({
    required this.totalRevenue,
    required this.totalOrders,
    required this.menuCompletoCount,
    required this.soloSegundoCount,
    required this.dishSales,
  });

  factory SalesReport.fromJson(Map<String, dynamic> json) {
    var dishList = json['dishSales'] as List;
    List<DishSale> dishes = dishList.map((i) => DishSale.fromJson(i)).toList();

    return SalesReport(
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalOrders: json['totalOrders'],
      menuCompletoCount: json['menuCompletoCount'],
      soloSegundoCount: json['soloSegundoCount'],
      dishSales: dishes,
    );
  }
}

class DishSale {
  final String dishName;
  final int quantitySold;

  DishSale({required this.dishName, required this.quantitySold});

  factory DishSale.fromJson(Map<String, dynamic> json) {
    return DishSale(
      dishName: json['dishName'],
      quantitySold: json['quantitySold'],
    );
  }
}