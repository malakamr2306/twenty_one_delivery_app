import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final Color _signatureRed = const Color(0xFFBB1010);
  final Color _secondaryColor = Colors.grey[800]!;
  List<Map<String, dynamic>> _allDeliveries = [];
  List<Map<String, dynamic>> _filteredDeliveries = [];
  bool _isLoading = false;
  String _selectedFilter = 'all';
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadMockSchedule();
  }

  Future<void> _loadMockSchedule() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    
    _now = DateTime.now();
    final dateFormat = DateFormat('EEE, MMM d');
    
    final mockData = List.generate(30, (index) {
      final statuses = ['pending', 'in_progress', 'completed'];
      final date = _now.add(Duration(days: index % 7));
      final hour = 8 + (index % 10);
      
      return {
        'id': (2000 + index).toString(),
        'address': _generateCairoAddress(index),
        'timeWindow': '${hour}:00 ${hour < 12 ? 'AM' : 'PM'} - ${hour + 2}:00 ${hour + 2 < 12 ? 'AM' : 'PM'}',
        'customerName': _generateEgyptianName(index),
        'status': statuses[index % statuses.length],
        'notes': _generateNotes(index),
        'date': dateFormat.format(date),
        'dateObj': date,
        'amount': 'EGP ${150 + (index * 50)}',
        'items': '${3 + (index % 6)} items',
        'phone': '01${index % 2 == 0 ? '0' : '2'}${34567890 + index}',
        'paymentType': index % 3 == 0 ? 'Cash' : 'Card',
      };
    });

    setState(() {
      _allDeliveries = mockData;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    setState(() {
      switch (_selectedFilter) {
        case 'today':
          _filteredDeliveries = _allDeliveries.where((delivery) {
            final deliveryDate = delivery['dateObj'] as DateTime;
            return _isSameDay(deliveryDate, _now);
          }).toList();
          break;
        case 'pending':
          _filteredDeliveries = _allDeliveries.where((delivery) => delivery['status'] == 'pending').toList();
          break;
        case 'in_progress':
          _filteredDeliveries = _allDeliveries.where((delivery) => delivery['status'] == 'in_progress').toList();
          break;
        case 'completed':
          _filteredDeliveries = _allDeliveries.where((delivery) => delivery['status'] == 'completed').toList();
          break;
        case 'cash':
          _filteredDeliveries = _allDeliveries.where((delivery) => delivery['paymentType'] == 'Cash').toList();
          break;
        case 'card':
          _filteredDeliveries = _allDeliveries.where((delivery) => delivery['paymentType'] == 'Card').toList();
          break;
        default:
          _filteredDeliveries = List.from(_allDeliveries);
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _generateCairoAddress(int index) {
    final districts = [
      'Downtown Cairo', 'Zamalek', 'Garden City', 'Maadi', 
      'Nasr City', 'Heliopolis', '6th of October', 'New Cairo',
      'Mohandessin', 'Dokki', 'Agouza', 'Haram', 'Faisal',
      'Sheikh Zayed', 'Madinaty', 'Rehab City', 'Katameya'
    ];
    final streets = [
      'Nile Corniche', 'Pyramids Road', 'Sudan St', 'Lebanon Sq',
      'Tahrir St', 'Ramses St', 'Abbas El Akkad', 'Makram Ebeid'
    ];
    return '${streets[index % streets.length]}, ${districts[index % districts.length]}, Cairo';
  }

  String _generateEgyptianName(int index) {
    final firstNames = [
      'Ahmed', 'Mohamed', 'Mahmoud', 'Ali', 'Omar', 'Youssef', 
      'Ibrahim', 'Hassan', 'Karim', 'Adel', 'Samir', 'Tarek',
      'Hany', 'Wael', 'Khaled', 'Amr'
    ];
    final lastNames = [
      'El-Sayed', 'Abdallah', 'Fathy', 'Hussein', 'Kamel', 
      'Mostafa', 'Salem', 'Rashad', 'Mahmoud', 'Ibrahim',
      'Osman', 'Shawky', 'Zaki', 'Farouk', 'Hamdy'
    ];
    return '${firstNames[index % firstNames.length]} ${lastNames[index % lastNames.length]}';
  }

  String _generateNotes(int index) {
    final notes = [
      'Call before arrival',
      'Gate code: ${1234 + index}',
      'Leave with security',
      'Fragile items - handle with care',
      'Exact change preferred',
      'No elevator - ${3 + (index % 5)}th floor',
      'Ring doorbell twice',
      'Building behind mosque',
      'Apartment on rooftop',
      'Call upon arrival',
      'Leave at front desk if not home',
      'Neighbor will accept if not available',
      'Cash only - no change available',
      'Parking available in back',
      'Beware of dog',
      'Use side entrance'
    ];
    return notes[index % notes.length];
  }

  void _confirmDelivery(int index) {
    if (index < 0 || index >= _filteredDeliveries.length) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delivery'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order #${_filteredDeliveries[index]['id']}'),
            const SizedBox(height: 8),
            Text(
              _filteredDeliveries[index]['address'].toString(), 
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _signatureRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              setState(() {
                _filteredDeliveries[index]['status'] = 'completed';
                final id = _filteredDeliveries[index]['id'];
                final mainIndex = _allDeliveries.indexWhere((d) => d['id'] == id);
                if (mainIndex != -1) {
                  _allDeliveries[mainIndex]['status'] = 'completed';
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Delivery #${_filteredDeliveries[index]['id']} marked complete'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard(Map<String, dynamic> delivery, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDeliveryDetails(delivery, index),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${delivery['id']}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _secondaryColor,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(delivery['status'].toString()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(delivery['status'].toString()),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.calendar_today, delivery['date'].toString()),
              _buildInfoRow(Icons.location_on, delivery['address'].toString()),
              _buildInfoRow(Icons.access_time, delivery['timeWindow'].toString()),
              _buildInfoRow(Icons.person, delivery['customerName'].toString()),
              _buildInfoRow(Icons.phone, delivery['phone'].toString()),
              _buildInfoRow(
                delivery['paymentType'] == 'Cash' ? Icons.money : Icons.credit_card,
                'Payment: ${delivery['paymentType']}'
              ),
              if (delivery['notes'] != null && delivery['notes'].toString().isNotEmpty)
                _buildInfoRow(Icons.note, delivery['notes'].toString()),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        delivery['amount'].toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _signatureRed,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        delivery['items'].toString(),
                        style: TextStyle(
                          color: _secondaryColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (delivery['status'] != 'completed')
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _signatureRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onPressed: () => _confirmDelivery(index),
                      child: const Text(
                        'Complete',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: _secondaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeliveryDetails(Map<String, dynamic> delivery, int index) {
    final TextEditingController _notesController = TextEditingController(
      text: delivery['notes'].toString());
    bool _isEditing = false;
    int _selectedIndex = _allDeliveries.indexWhere((d) => d['id'] == delivery['id']);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${delivery['id']}',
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
                    const Divider(),
                    _buildDetailRow('Date', delivery['date'].toString()),
                    _buildDetailRow('Time Window', delivery['timeWindow'].toString()),
                    _buildDetailRow('Customer', delivery['customerName'].toString()),
                    _buildDetailRow('Phone', delivery['phone'].toString()),
                    _buildDetailRow('Address', delivery['address'].toString()),
                    _buildDetailRow('Items', delivery['items'].toString()),
                    _buildDetailRow('Amount', delivery['amount'].toString()),
                    _buildDetailRow('Payment', delivery['paymentType'].toString()),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 100,
                            child: Text(
                              'Notes',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _secondaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _isEditing
                                ? TextField(
                                    controller: _notesController,
                                    maxLines: 3,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      hintText: 'Enter notes',
                                    ),
                                  )
                                : Text(delivery['notes']?.toString() ?? 'No notes'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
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
                              ),
                              onPressed: () => setState(() => _isEditing = false),
                              child: const Text('CANCEL', style: TextStyle(color: Colors.white)),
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
                            ),
                            onPressed: () {
                              if (_isEditing) {
                                setState(() {
                                  _allDeliveries[_selectedIndex]['notes'] = _notesController.text;
                                  _filteredDeliveries[index]['notes'] = _notesController.text;
                                  _isEditing = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Delivery updated'),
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
                    if (delivery['status'] != 'completed')
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _signatureRed,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _confirmDelivery(index);
                            },
                            child: const Text(
                              'MARK AS COMPLETED',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _secondaryColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending': return 'PENDING';
      case 'in_progress': return 'IN PROGRESS';
      case 'completed': return 'COMPLETED';
      default: return status.toUpperCase();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'in_progress': return Colors.blue;
      case 'completed': return Colors.green;
      default: return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String tempSelectedFilter = _selectedFilter;
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter Deliveries'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFilterOption('All Deliveries', 'all', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('Today', 'today', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('Pending', 'pending', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('In Progress', 'in_progress', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('Completed', 'completed', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('Cash Payments', 'cash', tempSelectedFilter),
                    const Divider(height: 1),
                    _buildFilterOption('Card Payments', 'card', tempSelectedFilter),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _signatureRed,
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedFilter = tempSelectedFilter;
                      _applyFilter();
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Apply', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption(String text, String value, String selectedValue) {
    return ListTile(
      title: Text(text),
      leading: Radio<String>(
        value: value,
        groupValue: selectedValue,
        activeColor: _signatureRed,
        onChanged: (String? value) {
          if (value != null) {
            Navigator.pop(context);
            setState(() {
              _selectedFilter = value;
              _applyFilter();
            });
          }
        },
      ),
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _selectedFilter = value;
          _applyFilter();
        });
      },
    );
  }

  String _getFilterDescription(String filter) {
    switch (filter) {
      case 'today': return 'Showing today\'s deliveries';
      case 'pending': return 'Showing pending deliveries';
      case 'in_progress': return 'Showing in-progress deliveries';
      case 'completed': return 'Showing completed deliveries';
      case 'cash': return 'Showing cash payments';
      default: return 'Showing all deliveries';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Schedule'),
        backgroundColor: _signatureRed,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
            tooltip: 'Filter deliveries',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMockSchedule,
              color: _signatureRed,
              child: _filteredDeliveries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'No deliveries found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getFilterDescription(_selectedFilter),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loadMockSchedule,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _signatureRed,
                            ),
                            child: const Text('Reload Deliveries', style: TextStyle(color: Colors.white),),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 12, bottom: 24),
                      itemCount: _filteredDeliveries.length,
                      itemBuilder: (context, index) {
                        return _buildDeliveryCard(_filteredDeliveries[index], index);
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadMockSchedule,
        backgroundColor: _signatureRed,
        child: const Icon(Icons.refresh, color: Colors.white),
        tooltip: 'Refresh deliveries',
      ),
    );
  }
}
