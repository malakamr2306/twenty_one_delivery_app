import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order.dart';
import 'on_site_screen.dart';
import '../services/api_service.dart';

const Color signatureRed = Color(0xFFBB1010);

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  final Order? initialOrder;

  const OrderDetailsScreen({super.key, required this.orderId, this.initialOrder});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Timer _timer;
  int _remainingSeconds = 300;
  Order? _order;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _loadOrderDetails();
    _startTimer();
  }

  Future<void> _loadOrderDetails() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });
      
      final orderDetails = await ApiService.getOrderDetails(widget.orderId);
      setState(() {
        _order = orderDetails;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load order details: ${e.toString()}';
        _isLoading = false;
      });
      
      if (e.toString().contains('Authentication failed')) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds == 0) {
        _timer.cancel();
        _timeExpired();
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _timeExpired() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Time expired! You didn't verify the order in time."),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.pop(context);
  }

  void _goToOnSiteScreen() {
    _timer.cancel();
    if (_order != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OnSiteScreen(order: _order!),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    if (_isLoading) {
      return  Scaffold(
        appBar: AppBar(
          title: Text('Order Details'),
          backgroundColor: signatureRed,
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Order Details'),
          backgroundColor: signatureRed,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadOrderDetails,
                style: ElevatedButton.styleFrom(backgroundColor: signatureRed),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Order Details'),
          backgroundColor: signatureRed,
        ),
        body: const Center(child: Text('Order not found')),
      );
    }

    final totalItems = _order!.items.fold<int>(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Check the items before proceeding:', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _order!.items.length,
                itemBuilder: (_, index) {
                  final item = _order!.items[index];
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text('EGP ${item.price.toStringAsFixed(2)}'),
                    trailing: Text('x${item.quantity}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Total items: $totalItems',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Total amount: EGP ${_order!.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Time left: $minutes:$seconds',
              style: const TextStyle(fontSize: 16, color: signatureRed, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _goToOnSiteScreen,
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Received', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}