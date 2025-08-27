import 'package:flutter/material.dart';

const Color signatureRed = Color(0xFFBB1010);

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final List<Map<String, dynamic>> _deliveries = [];

  @override
  void initState() {
    super.initState();
    _loadDeliveries();
  }

  void _loadDeliveries() {
    setState(() {
      _deliveries.addAll([
        {
          'id': '#7890',
          'amount': 120.50,
          'tip': 10.00,
          'time': DateTime.now().subtract(const Duration(hours: 2)),
          'status': 'completed',
          'items': [
            {'name': 'Coffee', 'price': 25.00},
            {'name': 'Bread', 'price': 15.00},
          ]
        },
        {
          'id': '#7889',
          'amount': 85.75,
          'tip': 5.00,
          'time': DateTime.now().subtract(const Duration(hours: 4)),
          'status': 'completed',
          'items': [
            {'name': 'Sandwich', 'price': 45.00},
            {'name': 'Juice', 'price': 12.00},
          ]
        },
      ]);
    });
  }

  double _calculateTotal() {
    return _deliveries.fold(0, (sum, delivery) => sum + (delivery['amount'] + delivery['tip']));
  }

  double _calculateTips() {
    return _deliveries.fold(0, (sum, delivery) => sum + delivery['tip']);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _simulateNewDelivery,
        child: const Icon(Icons.add),
        backgroundColor: signatureRed,
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      signatureRed,
                      signatureRed.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.account_balance_wallet, size: 60, color: Colors.white),
                    const SizedBox(height: 16),
                    const Text(
                      'Total Collected',
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'EGP ${_calculateTotal().toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white, 
                        fontSize: 32, 
                        fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            pinned: true,
            backgroundColor: signatureRed,
          ),
          if (_deliveries.isEmpty)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == 0) return _buildStatsCard();
                  return _buildDeliveryCard(index - 1);
                },
                childCount: _deliveries.length + 1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('This Week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatTile(
                  value: '${_deliveries.length}',
                  label: 'Deliveries',
                  icon: Icons.delivery_dining,
                ),
                _StatTile(
                  value: 'EGP ${_calculateTips().toStringAsFixed(2)}',
                  label: 'Tips',
                  icon: Icons.thumb_up,
                ),
                const _StatTile(
                  value: '4.9★',
                  label: 'Rating',
                  icon: Icons.star,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryCard(int index) {
    final delivery = _deliveries[index];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text('Order ${delivery['id']}'),
        subtitle: Text(_formatDate(delivery['time'])),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'EGP ${delivery['amount'].toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: signatureRed,
              ),
            ),
            if (delivery['tip'] > 0)
              Text(
                '+EGP ${delivery['tip'].toStringAsFixed(2)} tip',
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
          ],
        ),
        onTap: () => _showDeliveryDetails(delivery),
      ),
    );
  }

  void _showDeliveryDetails(Map<String, dynamic> delivery) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Order ${delivery['id']}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Items Delivered', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...delivery['items'].map<Widget>((item) => ListTile(
                title: Text(item['name']),
                trailing: Text('EGP ${item['price'].toStringAsFixed(2)}'),
              )).toList(),
              const Divider(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: signatureRed,
                ),
                child: const Text('Close', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _simulateNewDelivery() {
    final newId = '#${(int.parse(_deliveries.first['id'].substring(1)) + 1)}';
    setState(() {
      _deliveries.insert(0, {
        'id': newId,
        'amount': 92.40,
        'tip': 7.00,
        'time': DateTime.now(),
        'status': 'completed',
        'items': [
          {'name': 'Cheese', 'price': 55.00},
          {'name': 'Tomatoes', 'price': 5.00},
        ]
      });
    });
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatTile({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: signatureRed, size: 30),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}