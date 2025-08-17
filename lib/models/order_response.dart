class OrderResponse {
  final int id;
  final String orderType;
  final double totalPrice;
  final List<String> items;

  OrderResponse({
    required this.id,
    required this.orderType,
    required this.totalPrice,
    required this.items,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    var itemsFromJson = json['items'] as List;
    List<String> itemsList = itemsFromJson.map((i) => i['dishName'] as String).toList();

    return OrderResponse(
      id: json['id'],
      orderType: json['orderType'] == 'MENU_COMPLETO' ? 'Menú Completo' : 'Solo Segundo',
      totalPrice: (json['totalPrice'] as num).toDouble(),
      items: itemsList,
    );
  }
}