class Order {
  final int tableNumber;
  final List<OrderDetail> items;
  final int totalAmount;
  final String paymentMethod;
  final DateTime timestamp;

  Order({
    required this.tableNumber,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'tableNumber': tableNumber,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      tableNumber: map['tableNumber'] ?? 0,
      items: (map['items'] as List)
          .map((item) => OrderDetail.fromMap(item))
          .toList(),
      totalAmount: map['totalAmount'] ?? 0,
      paymentMethod: map['paymentMethod'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class OrderDetail {
  final String name;
  final String category;
  final int price;
  final int qty;

  OrderDetail({
    required this.name,
    required this.category,
    required this.price,
    required this.qty,
  });

  int get total => price * qty;

  Map<String, dynamic> toMap() {
    return {'name': name, 'category': category, 'price': price, 'qty': qty};
  }

  factory OrderDetail.fromMap(Map<String, dynamic> map) {
    return OrderDetail(
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      price: map['price'] ?? 0,
      qty: map['qty'] ?? 0,
    );
  }
}
