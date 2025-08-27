import 'package:flutter/material.dart';

const Color signatureRed = Color(0xFFBB1010);

class RecentDeliveriesScreen extends StatelessWidget {
  const RecentDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy recent deliveries data
    final deliveries = [
      {"id": "D001", "customer": "John Doe", "status": "Delivered", "time": "2 Aug 2025"},
      {"id": "D002", "customer": "Sarah Lee", "status": "Delivered", "time": "3 Aug 2025"},
      {"id": "D003", "customer": "EX1", "status": "Delivered", "time": "4 Aug 2025"},
      {"id": "D004", "customer": "EX2", "status": "Delivered", "time": "5 Aug 2025"},
      {"id": "D005", "customer": "EX3", "status": "Delivered", "time": "6 Aug 2025"},
      {"id": "D006", "customer": "EX4", "status": "Delivered", "time": "7 Aug 2025"},

    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recent Deliveries"),
        backgroundColor: signatureRed,
      ),
      body: ListView.builder(
        itemCount: deliveries.length,
        itemBuilder: (context, index) {
          final order = deliveries[index];
          return ListTile(
            leading: const Icon(Icons.delivery_dining, color: signatureRed),
            title: Text("Order ID: ${order['id']}"),
            subtitle: Text("${order['customer']} • ${order['status']}"),
            trailing: Text(order['time'] ?? ''),
          );
        },
      ),
    );
  }
}
