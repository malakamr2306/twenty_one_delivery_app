import 'package:flutter/material.dart';

const Color signatureRed = Color(0xFFBB1010);

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final safetyTips = [
      "🦺 Wear reflective clothing at night.",
      "📱 Keep your phone charged.",
      "🚗 Follow traffic rules strictly.",
      "❗ Report unsafe situations immediately."
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Safety"),
        backgroundColor: signatureRed,
      ),
      body: ListView.builder(
        itemCount: safetyTips.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const Icon(Icons.security, color: signatureRed),
            title: Text(safetyTips[index]),
          );
        },
      ),
    );
  }
}
