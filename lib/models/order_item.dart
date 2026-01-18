class OrderItem {
  final String name;
  final int price;
  int qty;
  bool isSelected;

  OrderItem({
    required this.name,
    required this.price,
    this.qty = 1,
    this.isSelected = false,
  });

  int get total => price * qty;
}
