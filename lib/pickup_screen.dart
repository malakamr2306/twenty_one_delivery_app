import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order.dart';
import 'order_details_screen.dart';
import '../services/api_service.dart';

const Color signatureRed = Color(0xFFBB1010);

class PickupScreen extends StatefulWidget {
  final Order order;

  const PickupScreen({super.key, required this.order});

  @override
  State<PickupScreen> createState() => _PickupScreenState();
}

class _PickupScreenState extends State<PickupScreen> {
  late Timer _timer;
  int _remainingSeconds = 600;
  bool _isMarkingPicked = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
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
        content: Text("Time expired! You didn't arrive in time."),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _goToOrderDetails() async {
    setState(() {
      _isMarkingPicked = true;
    });

    try {
      final success = await ApiService.markOrderPicked(widget.order.id);
      if (success) {
        _timer.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(orderId: widget.order.id, initialOrder: widget.order),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to mark order as picked'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      if (e.toString().contains('Authentication failed')) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } finally {
      setState(() {
        _isMarkingPicked = false;
      });
    }
  }

  void _showHelpDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact Supermarket Support',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Row(children: [Icon(Icons.phone), SizedBox(width: 10), Text('+20 101 234 5678')]),
              const SizedBox(height: 10),
              const Row(children: [Icon(Icons.email), SizedBox(width: 10), Text('support@21minutes.com')]),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: signatureRed,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Call Support', style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        );
      },
    );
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pickup Order'),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Proceed to the pickup location:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Text(
              widget.order.supermarketName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: signatureRed),
            ),
            const SizedBox(height: 10),
            Text(
              widget.order.customerAddress,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  const Text(
                    'Time to arrive:',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Text(
                    '$minutes:$seconds',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: signatureRed,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            _isMarkingPicked
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _goToOrderDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: signatureRed,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Arrived at Pickup', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _showHelpDialog,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: signatureRed),
                          ),
                          child: const Text('Need Help', style: TextStyle(color: signatureRed)),
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}