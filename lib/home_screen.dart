import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import 'order_details_screen.dart';

const Color signatureRed = Color(0xFFBB1010);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Order> _orders = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      setState(() {
        _loading = true;
        _error = '';
      });
      final orders = await ApiService.getAvailableOrders();
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Failed to fetch orders: $e";
        _loading = false;
      });
    }
  }

  Future<void> _acceptOrder(Order order) async {
    try {
      await ApiService.acceptOrder(order.id);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailsScreen(orderId: order.id, initialOrder: order),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to accept order: $e")),
      );
    }
  }

  Future<void> _rejectOrder(Order order) async {
    try {
      await ApiService.rejectOrder(order.id);
      setState(() {
        _orders.removeWhere((o) => o.id == order.id);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to reject order: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Orders"), backgroundColor: signatureRed),
        body: Center(child: Text(_error)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Available Orders"), backgroundColor: signatureRed),
      body: RefreshIndicator(
        onRefresh: _fetchOrders,
        child: ListView.builder(
          itemCount: _orders.length,
          itemBuilder: (context, index) {
            final order = _orders[index];
            return Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                title: Text("Order #${order.id} - ${order.customerName}"),
                subtitle: Text(order.customerAddress),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => _rejectOrder(order),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: () => _acceptOrder(order),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
