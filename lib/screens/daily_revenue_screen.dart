import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';

class DailyRevenueScreen extends StatelessWidget {
  const DailyRevenueScreen({super.key});

  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    return Scaffold(
      appBar: AppBar(title: const Text('Doanh thu hôm nay 💰')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where(
              'timestamp',
              isGreaterThanOrEqualTo: startOfDay.toIso8601String(),
            )
            .where('timestamp', isLessThanOrEqualTo: endOfDay.toIso8601String())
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
          final orders = docs
              .map((doc) => Order.fromMap(doc.data() as Map<String, dynamic>))
              .toList();

          if (orders.isEmpty) {
            return const Center(child: Text('Chưa có bán hàng hôm nay'));
          }

          int totalRevenue = 0;
          final paymentMethods = <String, int>{};
          final tableOrders = <int, int>{};

          for (var order in orders) {
            totalRevenue += order.totalAmount;
            paymentMethods[order.paymentMethod] =
                (paymentMethods[order.paymentMethod] ?? 0) + order.totalAmount;
            tableOrders[order.tableNumber] =
                (tableOrders[order.tableNumber] ?? 0) + 1;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== TỔNG DOANH THU =====
                Card(
                  elevation: 4,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tổng doanh thu',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${formatPrice(totalRevenue)} đ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${orders.length} đơn hàng',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ===== THEO PHƯƠNG THỨC THANH TOÁN =====
                const Text(
                  'Theo phương thức thanh toán',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...paymentMethods.entries.map(
                  (entry) => Card(
                    child: ListTile(
                      leading: _getPaymentIcon(entry.key),
                      title: Text(entry.key),
                      trailing: Text(
                        '${formatPrice(entry.value)} đ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ===== SỐ LẦN GỌI MỖi BÀN =====
                const Text(
                  'Số lần gọi mỗi bàn',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tableOrders.entries
                      .map(
                        (entry) => Chip(
                          avatar: const CircleAvatar(
                            child: Icon(Icons.chair, size: 16),
                          ),
                          label: Text('Bàn ${entry.key}: ${entry.value}x'),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _getPaymentIcon(String method) {
    if (method.contains('mặt')) {
      return const Icon(Icons.money, color: Colors.green);
    } else if (method.contains('Khoản')) {
      return const Icon(Icons.account_balance, color: Colors.blue);
    } else {
      return const Icon(Icons.credit_card, color: Colors.orange);
    }
  }
}
