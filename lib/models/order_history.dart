class OrderHistory {
  final int id;
  final String orderTimestamp;
  final double totalPrice;
  final String userName;
  final List<OrderItemHistory> items;

  OrderHistory({
    required this.id,
    required this.orderTimestamp,
    required this.totalPrice,
    required this.userName,
    required this.items,
  });

  factory OrderHistory.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List;
    List<OrderItemHistory> items = itemsList.map((i) => OrderItemHistory.fromJson(i)).toList();

    return OrderHistory(
      id: json['id'],
      orderTimestamp: json['orderTimestamp'],
      totalPrice: json['totalPrice'].toDouble(),
      userName: json['userName'],
      items: items,
    );
  }
}

class OrderItemHistory {
  final String dishName;

  OrderItemHistory({required this.dishName});

  factory OrderItemHistory.fromJson(Map<String, dynamic> json) {
    return OrderItemHistory(
      dishName: json['dishName'],
    );
  }
}