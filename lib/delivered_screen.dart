import 'package:flutter/material.dart';
import '../models/order.dart';

const Color signatureRed = Color(0xFFBB1010);

class DeliveredScreen extends StatelessWidget {
  final Order order;

  const DeliveredScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Delivered'),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              'Order Successfully Delivered!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _infoRow('Order ID:', order.id.toString()),
            _infoRow('Customer:', order.customerName),
            _infoRow('Address:', order.customerAddress),
            _infoRow('Payment Type:', order.paymentType.displayName),
            _infoRow('Total Amount:', 'EGP ${order.totalAmount.toStringAsFixed(2)}'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Back to Home', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}