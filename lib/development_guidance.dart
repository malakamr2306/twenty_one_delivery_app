import 'package:flutter/material.dart';

const Color signatureRed = Color(0xFFBB1010);

class DevelopmentGuidanceScreen extends StatelessWidget {
  const DevelopmentGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      "💡 Always keep your delivery bag clean.",
      "🕒 Manage your time to avoid late deliveries.",
      "📞 Communicate with customers if delayed.",
      "🚦 Follow all traffic rules."
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Development & Guidance"),
        backgroundColor: signatureRed,
      ),
      body: ListView.builder(
        itemCount: tips.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.check_circle, color: signatureRed),
            title: Text(tips[index]),
          );
        },
      ),
    );
  }
}
