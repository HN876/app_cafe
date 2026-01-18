import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_item.dart';
import '../models/order.dart';
import '../models/category.dart';
import 'package:app_caffe/screens/payment_screen.dart';

class MenuScreen extends StatefulWidget {
  final int tableNumber;

  const MenuScreen({super.key, required this.tableNumber});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  DrinkCategory selectedCategory = DrinkCategory.all;
  List<OrderItem> cart = [];

  // ===== ADD TO CART =====
  void addToCart(String name, int price) {
    final index = cart.indexWhere((e) => e.name == name);

    setState(() {
      if (index >= 0) {
        cart[index].qty++;
      } else {
        cart.add(OrderItem(name: name, price: price));
      }
    });
  }

  // ===== TOTAL PRICE =====
  int get total => cart.fold(0, (sum, item) => sum + item.total);

  // ===== TOTAL SELECTED PRICE =====
  int get selectedTotal =>
      cart.fold(0, (sum, item) => sum + (item.isSelected ? item.total : 0));

  // ===== FORMAT PRICE =====
  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('1992 COFFEE & TEA')),
      body: Column(
        children: [
          // ===== CATEGORY BUTTONS =====
          Padding(
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _categoryBtn(DrinkCategory.all),
                  _categoryBtn(DrinkCategory.coffee),
                  _categoryBtn(DrinkCategory.tea),
                  _categoryBtn(DrinkCategory.smoothies),
                  _categoryBtn(DrinkCategory.softDrink),
                  _categoryBtn(DrinkCategory.juice),
                  _categoryBtn(DrinkCategory.tobacco),
                ],
              ),
            ),
          ),

          const Divider(),

          // ===== DRINK LIST =====
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: selectedCategory == DrinkCategory.all
                  ? FirebaseFirestore.instance.collection('drinks').snapshots()
                  : FirebaseFirestore.instance
                        .collection('drinks')
                        .where('category', isEqualTo: selectedCategory.value)
                        .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Lỗi Firestore 😵'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text('Không có món nào 😢'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index];
                    final docData = data.data() as Map<String, dynamic>;

                    // tránh crash nếu thiếu field
                    if (!docData.containsKey('name') ||
                        !docData.containsKey('category') ||
                        !docData.containsKey('price')) {
                      return const SizedBox();
                    }

                    return ListTile(
                      leading: const Icon(Icons.local_drink),
                      title: Text(data['name']),
                      trailing: Text('${formatPrice(data['price'])} đ'),
                      onTap: () {
                        addToCart(data['name'], data['price']);
                      },
                    );
                  },
                );
              },
            ),
          ),

          // ===== CART =====
          if (cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.brown.shade100,
                border: const Border(top: BorderSide()),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...cart.map(
                    (e) => CheckboxListTile(
                      value: e.isSelected,
                      onChanged: (value) {
                        setState(() {
                          e.isSelected = value ?? false;
                        });
                      },
                      title: Text('${e.name} x${e.qty}'),
                      secondary: Text('${formatPrice(e.total)} đ'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tổng tiền',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${formatPrice(selectedTotal)} đ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selectedTotal == 0
                          ? null
                          : () async {
                              final selectedItems = cart
                                  .where((item) => item.isSelected)
                                  .toList();
                              final orderDetails = selectedItems
                                  .map(
                                    (item) => OrderDetail(
                                      name: item.name,
                                      category: '',
                                      price: item.price,
                                      qty: item.qty,
                                    ),
                                  )
                                  .toList();

                              final method = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PaymentScreen(
                                    tableNumber: widget.tableNumber,
                                    totalAmount: selectedTotal,
                                    items: orderDetails,
                                  ),
                                ),
                              );

                              if (method != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Đã thanh toán ${formatPrice(selectedTotal)} đ bằng $method',
                                    ),
                                  ),
                                );

                                setState(() {
                                  cart.removeWhere((item) => item.isSelected);
                                });
                              }
                            },
                      child: const Text('THANH TOÁN'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ===== CATEGORY BUTTON =====
  Widget _categoryBtn(DrinkCategory category) {
    final isSelected = selectedCategory == category;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedCategory = category;
          });
        },
        child: Card(
          color: isSelected ? Colors.brown : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Text(
              category.displayName,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
