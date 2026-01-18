import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';

class PaymentScreen extends StatefulWidget {
  final int tableNumber;
  final int totalAmount;
  final List<OrderDetail> items;

  const PaymentScreen({
    super.key,
    required this.tableNumber,
    required this.totalAmount,
    required this.items,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = '';
  final _tableController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tableController.text = widget.tableNumber.toString();
  }

  @override
  void dispose() {
    _tableController.dispose();
    super.dispose();
  }

  void _saveOrder() async {
    if (_tableController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập số bàn')));
      return;
    }

    final tableNumber = int.parse(_tableController.text);
    final order = Order(
      tableNumber: tableNumber,
      items: widget.items,
      totalAmount: widget.totalAmount,
      paymentMethod: selectedMethod,
      timestamp: DateTime.now(),
    );

    try {
      await FirebaseFirestore.instance.collection('orders').add(order.toMap());

      if (mounted) {
        Navigator.pop(context, selectedMethod);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán 💳')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _tableController,
              keyboardType: TextInputType.number,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Số bàn',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.chair),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tổng tiền: ${widget.totalAmount} đ',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            _paymentOption('Tiền mặt 💵', 'Tiền mặt 💵'),
            _paymentOption('Chuyển Khoản 📱', 'Chuyển khoản 📱'),
            _paymentOption('Thẻ tín dụng 💳', 'Thẻ tín dụng 💳'),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedMethod.isEmpty ? null : _saveOrder,
                child: const Text('Xác nhận thanh toán'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentOption(String value, String label) {
    final isSelected = selectedMethod == value;

    return Card(
      color: isSelected ? Colors.brown[300] : null,
      child: ListTile(
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check, color: Colors.white)
            : null,
        onTap: () {
          setState(() {
            selectedMethod = value;
          });
        },
      ),
    );
  }
}
