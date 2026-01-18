import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử bán nước 📊')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Lỗi tải dữ liệu'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('Chưa có đơn hàng nào'));
          }

          final orders = docs
              .map((doc) => Order.fromMap(doc.data() as Map<String, dynamic>))
              .toList();

          // Group by tableNumber
          final groupedByTable = <int, List<Order>>{};
          for (var order in orders) {
            if (!groupedByTable.containsKey(order.tableNumber)) {
              groupedByTable[order.tableNumber] = [];
            }
            groupedByTable[order.tableNumber]!.add(order);
          }

          final tableNumbers = groupedByTable.keys.toList()
            ..sort((a, b) => a.compareTo(b));

          return ListView.builder(
            itemCount: tableNumbers.length,
            itemBuilder: (context, index) {
              final tableNumber = tableNumbers[index];
              final tableOrders = groupedByTable[tableNumber]!;
              final totalAmount = tableOrders.fold<int>(
                0,
                (sum, order) => sum + order.totalAmount,
              );
              final paymentMethods = tableOrders
                  .map((o) => o.paymentMethod)
                  .toSet()
                  .toList();

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.receipt),
                  title: Text('Bàn $tableNumber'),
                  subtitle: Text(
                    '${tableOrders.length} lần thanh toán • ${paymentMethods.join(", ")}',
                  ),
                  trailing: Text(
                    '${formatPrice(totalAmount)} đ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) =>
                          _buildTableOrders(tableNumber, tableOrders),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')} ${time.day}/${time.month}/${time.year}';
  }

  Widget _buildTableOrders(int tableNumber, List<Order> orders) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chi tiết bàn $tableNumber',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Lần ${index + 1}: ${order.paymentMethod}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _formatTime(order.timestamp),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...order.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.name} x${item.qty}'),
                                Text('${formatPrice(item.total)} đ'),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Tổng',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${formatPrice(order.totalAmount)} đ',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
