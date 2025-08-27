import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('🔒 Privacy Policy'),
        backgroundColor: Colors.red,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPolicyCard(
              icon: '🛡️',
              title: 'Your Privacy Matters',
              content: 'We are committed to protecting your personal information and being transparent about what we collect.',
            ),
            SizedBox(height: 16),
            _buildPolicyCard(
              icon: '📌',
              title: 'Data Collection',
              content: 'We only collect essential information needed for delivery services:\n\n'
                      '• Your contact details 📱\n'
                      '• Delivery location 🗺️\n'
                      '• Order information 🛒',
            ),
            SizedBox(height: 16),
            _buildPolicyCard(
              icon: '🔐',
              title: 'Data Protection',
              content: '• All stored data is encrypted with AES-256 encryption\n'
                      '• Regular security audits conducted 🛠️\n'
                      '• Secure payment processing 💳',
            ),
            SizedBox(height: 16),
            _buildPolicyCard(
              icon: '🚫',
              title: 'Data Sharing',
              content: '• We do not share your data with third parties\n'
                      '• No selling of personal information\n'
                      '• Exception: Legal requirements only ⚖️',
            ),
            SizedBox(height: 16),
            _buildPolicyCard(
              icon: '📍',
              title: 'Location Data',
              content: '• Used only for delivery purposes 🚚\n'
                      '• Not stored after delivery completion\n'
                      '• You can disable location anytime in settings ⚙️',
            ),
            SizedBox(height: 16),
            _buildPolicyCard(
              icon: '📝',
              title: 'Your Rights',
              content: '• Access your personal data 📂\n'
                      '• Request data correction ✏️\n'
                      '• Delete your account 🗑️\n'
                      '• Opt-out of data collection 🚪',
            ),
            SizedBox(height: 24),
            Text(
              'Last updated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyCard({required String icon, required String title, required String content}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(icon, style: TextStyle(fontSize: 24)),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}