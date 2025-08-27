import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({Key? key}) : super(key: key);

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Color _signatureRed = const Color(0xFFBB1010);
  final Color _secondaryColor = Colors.grey[800]!;
  
  final List<List<Map<String, dynamic>>> _tabData = [
    // Messages
    [
      {
        'id': '1',
        'title': 'Welcome to 21 Minutes Delivery!',
        'subtitle': 'New account created',
        'body': 'Thank you for joining our delivery team in Cairo. Please complete your profile to start accepting deliveries.',
        'read': false,
        'date': 'Today',
        'important': true,
      },
      {
        'id': '2',
        'title': 'Ramadan Schedule Update',
        'subtitle': 'Working hours adjustment',
        'body': 'During Ramadan, delivery hours will be from 10 AM to 4 AM. Please check your updated schedule.',
        'read': true,
        'date': 'Yesterday',
        'important': true,
      },
      {
        'id': '3',
        'subtitle': 'New feature available',
        'title': 'In-App Wallet Update',
        'body': 'You can now track your earnings and withdraw directly from the app. Go to Wallet section to try it.',
        'read': true,
        'date': DateFormat('MMM d').format(DateTime.now().subtract(const Duration(days: 5))),
      }
    ],
    // Promotions
    [
      {
        'id': '1',
        'title': 'Eid Bonus Week',
        'subtitle': 'Limited time offer',
        'body': 'Get 25% extra on all deliveries from April 10-17. Minimum 5 deliveries per day required.',
        'date': DateFormat('MMM d').format(DateTime.now().subtract(const Duration(days: 3))),
      },
      {
        'id': '2',
        'title': 'Weekend Special',
        'subtitle': 'Friday-Saturday',
        'body': 'Earn 20% more on all deliveries this weekend between 6 PM and midnight.',
        'date': DateFormat('MMM d').format(DateTime.now().subtract(const Duration(days: 7))),
      }
    ],
    // To-Do
    [
      {
        'id': '1',
        'title': 'Complete Safety Training',
        'subtitle': 'Due tomorrow',
        'body': 'Mandatory safety training must be completed before accepting deliveries.',
        'completed': false,
        'date': 'Today',
      },
      {
        'id': '2',
        'title': 'Update Vehicle Documents',
        'subtitle': 'Overdue',
        'body': 'Your motorcycle insurance needs renewal. Upload new documents in Profile section.',
        'completed': false,
        'date': DateFormat('MMM d').format(DateTime.now().subtract(const Duration(days: 10))),
      },
      {
        'id': '3',
        'title': 'Verify Mobile Number',
        'subtitle': 'Pending',
        'body': 'Please verify your mobile number to enable SMS notifications.',
        'completed': true,
        'date': DateFormat('MMM d').format(DateTime.now().subtract(const Duration(days: 15))),
      }
    ],
    // Alerts
    [
      {
        'id': '1',
        'title': 'System Maintenance',
        'subtitle': 'Tonight 2AM-4AM',
        'body': 'App will be unavailable during maintenance. Plan your deliveries accordingly.',
        'priority': 'high',
        'date': 'Today',
      },
      {
        'id': '2',
        'title': 'Traffic Alert: Tahrir Square',
        'subtitle': 'Road closures',
        'body': 'Avoid Tahrir Square area today due to demonstrations. Expect delays in downtown deliveries.',
        'priority': 'medium',
        'date': 'Yesterday',
      }
    ]
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTab(String text, IconData icon, int count) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: _secondaryColor),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: _secondaryColor)),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _signatureRed,
                shape: BoxShape.circle,
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListItem(int tabIndex, Map<String, dynamic> item) {
    final isTodo = tabIndex == 2;
    final isAlert = tabIndex == 3;
    final isUnreadMessage = tabIndex == 0 && item['read'] == false;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: isUnreadMessage ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isUnreadMessage ? _signatureRed.withOpacity(0.3) : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: isAlert
            ? CircleAvatar(
                backgroundColor: _getAlertColor(item['priority']),
                child: const Icon(Icons.warning, size: 20, color: Colors.white),
              )
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUnreadMessage ? _signatureRed.withOpacity(0.1) : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getTabIcon(tabIndex),
                  color: isUnreadMessage ? _signatureRed : _secondaryColor,
                ),
              ),
        title: Text(
          item['title'],
          style: TextStyle(
            fontWeight: isUnreadMessage ? FontWeight.bold : FontWeight.normal,
            color: _secondaryColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item['subtitle'], style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 2),
            Text(item['date'], style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
        trailing: isTodo
            ? Checkbox(
                value: item['completed'],
                onChanged: (value) => _toggleTodo(tabIndex, item['id'], value!),
                activeColor: _signatureRed,
              )
            : null,
        onTap: () => _showDetailDialog(tabIndex, item),
      ),
    );
  }

  void _toggleTodo(int tabIndex, String id, bool completed) {
    setState(() {
      _tabData[tabIndex] = _tabData[tabIndex].map((todo) => 
        todo['id'] == id ? {...todo, 'completed': completed} : todo
      ).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(completed ? 'Task marked complete' : 'Task pending'),
        backgroundColor: completed ? Colors.green : _signatureRed,
      ),
    );
  }

  void _showDetailDialog(int tabIndex, Map<String, dynamic> item) {
    if (tabIndex == 0) {
      setState(() {
        _tabData[0] = _tabData[0].map((msg) => 
          msg['id'] == item['id'] ? {...msg, 'read': true} : msg
        ).toList();
      });
    }

    final TextEditingController _editController = TextEditingController(text: item['body']);
    bool _isEditing = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _signatureRed,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: _secondaryColor),
                          const SizedBox(width: 8),
                          Text(item['date'], style: TextStyle(color: _secondaryColor)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['subtitle'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _secondaryColor,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _isEditing
                          ? TextField(
                              controller: _editController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: 'Enter details',
                              ),
                            )
                          : Text(item['body']),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          if (_isEditing)
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onPressed: () {
                                  setState(() => _isEditing = false);
                                },
                                child: const Text(
                                  'CANCEL',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          if (_isEditing) const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isEditing ? Colors.green : _signatureRed,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () {
                                if (_isEditing) {
                                  setState(() {
                                    _tabData[tabIndex] = _tabData[tabIndex].map((i) => 
                                      i['id'] == item['id'] ? {...i, 'body': _editController.text} : i
                                    ).toList();
                                  });
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Item updated'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } else {
                                  setState(() => _isEditing = true);
                                }
                              },
                              child: Text(
                                _isEditing ? 'SAVE' : 'EDIT',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildListView(int tabIndex) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        return;
      },
      color: _signatureRed,
      child: ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: _tabData[tabIndex].length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, index) => _buildListItem(tabIndex, _tabData[tabIndex][index]),
      ),
    );
  }

  IconData _getTabIcon(int tabIndex) {
    switch (tabIndex) {
      case 0: return Icons.email;
      case 1: return Icons.local_offer;
      case 2: return Icons.check_circle;
      case 3: return Icons.notifications;
      default: return Icons.error;
    }
  }

  Color _getAlertColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      default: return _signatureRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        backgroundColor: _signatureRed,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            _buildTab('Messages', Icons.email, 
              _tabData[0].where((m) => m['read'] == false).length),
            _buildTab('Promotions', Icons.local_offer, 0),
            _buildTab('To-Do', Icons.check_circle, 
              _tabData[2].where((t) => t['completed'] == false).length),
            _buildTab('Alerts', Icons.notifications, _tabData[3].length),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildListView(0),
          _buildListView(1),
          _buildListView(2),
          _buildListView(3),
        ],
      ),
    );
  }
}