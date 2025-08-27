import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order.dart';
import 'pickup_screen.dart';

const Color signatureRed = Color(0xFFBB1010);

class AcceptOrderScreen extends StatefulWidget {
  final Order order;

  const AcceptOrderScreen({super.key, required this.order});

  @override
  State<AcceptOrderScreen> createState() => _AcceptOrderScreenState();
}

class _AcceptOrderScreenState extends State<AcceptOrderScreen> {
  late Timer _timer;
  int _remainingSeconds = 120;
  bool _isAccepting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds == 0) {
        _timer.cancel();
        _autoReject();
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _autoReject() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Time's up! Order was not accepted."),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.pop(context);
  }

  void _acceptOrder() {
    setState(() {
      _isAccepting = true;
    });
    _timer.cancel();
    
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PickupScreen(order: widget.order),
        ),
      );
    });
  }

  void _rejectOrder() {
    _timer.cancel();
    Navigator.pop(context);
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
        title: const Text('New Delivery Order'),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You have a new order!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Supermarket:', widget.order.supermarketName),
            _buildInfoRow('Customer:', widget.order.customerName),
            _buildInfoRow('Address:', widget.order.customerAddress),
            _buildInfoRow('Payment:', widget.order.paymentType.displayName),
            _buildInfoRow('Total:', 'EGP ${widget.order.totalAmount.toStringAsFixed(2)}'),
            
            if (widget.order.notes.isNotEmpty) ...[
              const SizedBox(height: 15),
              _buildInfoRow('Notes:', widget.order.notes),
            ],
            
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  Text(
                    'Time left to accept:',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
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
            _isAccepting
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _acceptOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: signatureRed,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Accept Order',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _rejectOrder,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.grey),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
            ),
          ),
        ],
      ),
    );
  }
}