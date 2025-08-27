import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order.dart';
import 'delivered_screen.dart';
import '../services/api_service.dart';

const Color signatureRed = Color(0xFFBB1010);

class OnSiteScreen extends StatefulWidget {
  final Order order;

  const OnSiteScreen({super.key, required this.order});

  @override
  State<OnSiteScreen> createState() => _OnSiteScreenState();
}

class _OnSiteScreenState extends State<OnSiteScreen> {
  bool _arrived = false;
  late Timer _timer;
  int _remainingSeconds = 300;
  bool _isDelivering = false;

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
        content: Text("Time expired?? Please contact support."),
        backgroundColor: Colors.red,
      ),
    );
    setState(() {
      _arrived = false;
    });
  }

  void _onArrivedPressed() {
    setState(() {
      _arrived = true;
    });
    _startTimer();
  }

  Future<void> _onDeliveredPressed() async {
    setState(() {
      _isDelivering = true;
    });

    try {
      final success = await ApiService.markOrderDropped(widget.order);
      if (success) {
        _timer.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DeliveredScreen(order: widget.order),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to mark order as delivered'),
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
        _isDelivering = false;
      });
    }
  }

  @override
  void dispose() {
    if (_arrived) _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('On Site'),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Customer Information:', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            _infoRow('Name:', widget.order.customerName),
            _infoRow('Phone:', widget.order.customerPhone),
            _infoRow('Address:', widget.order.customerAddress),
            if (widget.order.notes.isNotEmpty) _infoRow('Notes:', widget.order.notes),
            _infoRow('Payment Type:', widget.order.paymentType.displayName),
            const Spacer(),
            if (_arrived)
              Column(
                children: [
                  Text(
                    'Time left: $minutes:$seconds',
                    style: const TextStyle(fontSize: 16, color: signatureRed, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _isDelivering
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _onDeliveredPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: signatureRed,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                          child: const Text('Delivered', style: TextStyle(color: Colors.white)),
                        ),
                ],
              )
            else
              ElevatedButton(
                onPressed: _onArrivedPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: signatureRed,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('On Site', style: TextStyle(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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