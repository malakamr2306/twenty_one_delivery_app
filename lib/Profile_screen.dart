import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

const Color signatureRed = Color(0xFFBB1010);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool showDeliveryZones = false;
  bool showWorkingHours = false;
  bool showEarningsReport = false;

  String displayName = 'Loading...';
  String email = 'Loading...';
  String password = 'password123';
  File? _profileImage;

  // Delivery tools data
  List<String> deliveryZones = ['Downtown', 'Business District', 'Residential Area'];
  Map<String, List<String>> workingHours = {
    'Monday': ['9:00 AM', '6:00 PM'],
    'Tuesday': ['9:00 AM', '6:00 PM'],
    'Wednesday': ['9:00 AM', '6:00 PM'],
    'Thursday': ['9:00 AM', '6:00 PM'],
    'Friday': ['9:00 AM', '6:00 PM'],
    'Saturday': ['10:00 AM', '4:00 PM'],
    'Sunday': ['Off'],
  };
  Map<String, dynamic> earningsReport = {
    'Weekly Earnings': 2500.00,
    'Deliveries Completed': 85,
    'Average Rating': 4.8,
    'Tips Received': 350.00,
  };

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      displayName = prefs.getString('displayName') ?? 'Unknown';
      email = prefs.getString('email') ?? 'No email';
      password = prefs.getString('password') ?? 'password123';
      
      // Load profile image path if exists
      final imagePath = prefs.getString('profileImagePath');
      if (imagePath != null) {
        _profileImage = File(imagePath);
      }
      
      // Load delivery tools preferences
      showDeliveryZones = prefs.getBool('showDeliveryZones') ?? false;
      showWorkingHours = prefs.getBool('showWorkingHours') ?? false;
      showEarningsReport = prefs.getBool('showEarningsReport') ?? false;
    });
    
    _nameController.text = displayName;
    _emailController.text = email;
    _passwordController.text = password;
  }

  Future<void> _saveProfileChanges() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('displayName', _nameController.text);
    await prefs.setString('email', _emailController.text);
    if (_passwordController.text.isNotEmpty && _passwordController.text != password) {
      await prefs.setString('password', _passwordController.text);
    }
    
    // Save profile image path if exists
    if (_profileImage != null) {
      await prefs.setString('profileImagePath', _profileImage!.path);
    }
    
    setState(() {
      displayName = _nameController.text;
      email = _emailController.text;
      if (_passwordController.text.isNotEmpty) {
        password = _passwordController.text;
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
  }

  Future<void> _pickImage() async {
    // Request permission first
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission denied')),
      );
      return;
    }

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profileImage = File(image.path);
      });
      // Save immediately when image is selected
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImagePath', _profileImage!.path);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Profile'),
        backgroundColor: signatureRed,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildStatsCards(),
            const SizedBox(height: 24),
            _buildAccountInfoSection(),
            const SizedBox(height: 24),
            _buildDeliveryToolsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: CircleAvatar(
            radius: 40,
            backgroundColor: signatureRed,
            backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
            child: _profileImage == null
                ? const Icon(Icons.person, size: 50, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: signatureRed,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _showEditProfileDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: signatureRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text(
                  'Edit Profile',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem("Today's Deliveries", '18', Icons.delivery_dining),
            _buildStatItem("Rating", '4.8', Icons.star),
            _buildStatItem("Days Active", '24', Icons.calendar_today),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: signatureRed.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: signatureRed),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: signatureRed,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildAccountInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildInfoRow('Username', displayName),
                const Divider(),
                _buildInfoRow('Email', email),
                const Divider(),
                _buildInfoRow('Password', '••••••••', isPassword: true),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isPassword)
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: _showEditProfileDialog,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryToolsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery Tools',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildToggleItem(
                title: 'Delivery Zones',
                value: showDeliveryZones,
                onChanged: (value) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('showDeliveryZones', value);
                  setState(() => showDeliveryZones = value);
                },
              ),
              if (showDeliveryZones) _buildDeliveryZonesContent(),
              const Divider(height: 1),
              _buildToggleItem(
                title: 'Working Hours',
                value: showWorkingHours,
                onChanged: (value) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('showWorkingHours', value);
                  setState(() => showWorkingHours = value);
                },
              ),
              if (showWorkingHours) _buildWorkingHoursContent(),
              const Divider(height: 1),
              _buildToggleItem(
                title: 'Earnings Report',
                value: showEarningsReport,
                onChanged: (value) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('showEarningsReport', value);
                  setState(() => showEarningsReport = value);
                },
              ),
              if (showEarningsReport) _buildEarningsReportContent(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryZonesContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Your Delivery Zones:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...deliveryZones.map((zone) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: signatureRed),
                const SizedBox(width: 8),
                Text(zone),
              ],
            ),
          )).toList(),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _showEditZonesDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: signatureRed,
              minimumSize: const Size(double.infinity, 40),
            ),
            child: const Text('Edit Zones', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditZonesDialog() {
    final TextEditingController zoneController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Delivery Zones'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your current delivery zones:'),
              const SizedBox(height: 8),
              ...deliveryZones.map((zone) => ListTile(
                title: Text(zone),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      deliveryZones.remove(zone);
                    });
                    Navigator.pop(context);
                    _showEditZonesDialog();
                  },
                ),
              )).toList(),
              const SizedBox(height: 16),
              TextField(
                controller: zoneController,
                decoration: const InputDecoration(
                  labelText: 'Add new zone',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (zoneController.text.isNotEmpty) {
                  setState(() {
                    deliveryZones.add(zoneController.text);
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Zone added successfully!')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
              ),
              child: const Text('Add Zone', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWorkingHoursContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Your Working Hours:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...workingHours.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  entry.value.join(' - '),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )).toList(),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _showEditHoursDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: signatureRed,
              minimumSize: const Size(double.infinity, 40),
            ),
            child: const Text('Edit Hours', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditHoursDialog() {
    final dayController = TextEditingController();
    final startController = TextEditingController();
    final endController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Working Hours'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: workingHours.keys.first,
                  items: workingHours.keys.map((String day) {
                    return DropdownMenuItem<String>(
                      value: day,
                      child: Text(day),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    dayController.text = newValue!;
                    final hours = workingHours[newValue]!;
                    if (hours.length > 1) {
                      startController.text = hours[0];
                      endController.text = hours[1];
                    } else {
                      startController.text = 'Off';
                      endController.text = 'Off';
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Select Day',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: startController,
                  decoration: const InputDecoration(
                    labelText: 'Start Time (e.g., 9:00 AM)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: endController,
                  decoration: const InputDecoration(
                    labelText: 'End Time (e.g., 5:00 PM)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final day = dayController.text;
                if (startController.text == 'Off' || endController.text == 'Off') {
                  workingHours[day] = ['Off'];
                } else {
                  workingHours[day] = [startController.text, endController.text];
                }
                setState(() {});
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Hours updated successfully!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
              ),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEarningsReportContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Your Earnings Report:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...earningsReport.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  entry.value is double 
                    ? 'EGP ${entry.value.toStringAsFixed(2)}'
                    : entry.value.toString(),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )).toList(),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report refreshed!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: signatureRed,
              minimumSize: const Size(double.infinity, 40),
            ),
            child: const Text('Refresh Report', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: signatureRed,
      ),
      onTap: () => onChanged(!value),
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: signatureRed,
                    backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                    child: _profileImage == null
                        ? const Icon(Icons.person, size: 50, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'New Password (leave empty to keep current)',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _saveProfileChanges();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
              ),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}