import 'package:flutter/material.dart';
import '../db/hive_boxes.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final box = Boxes.getProfile();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _detailsCtrl = TextEditingController();

  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = box.get('name') ?? '';
    _phoneCtrl.text = box.get('phone') ?? '';
    _detailsCtrl.text = box.get('details') ?? '';
  }

  void _saveProfile() {
    box.put('name', _nameCtrl.text);
    box.put('phone', _phoneCtrl.text);
    box.put('details', _detailsCtrl.text);

    setState(() => isEditing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile Saved")),
    );
  }

  InputDecoration _field(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.grey.shade600,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color editColor = Color(0xFFF5A623); // Orange
    final Color saveColor = Color(0xFF4CAF50); // Green

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.grey.shade300,
              child: Icon(Icons.person, size: 55, color: Colors.grey.shade700),
            ),

            const SizedBox(height: 25),

            // Section Title
            _sectionTitle("Personal Details"),

            // Form Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _nameCtrl,
                    enabled: isEditing,
                    decoration: _field("Name"),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _phoneCtrl,
                    enabled: isEditing,
                    keyboardType: TextInputType.phone,
                    decoration: _field("Phone Number"),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _detailsCtrl,
                    enabled: isEditing,
                    maxLines: 2,
                    decoration: _field("Details"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Edit / Save Button (COLOR DIFFERENCE ONLY)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (isEditing) {
                    _saveProfile();
                  } else {
                    setState(() => isEditing = true);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEditing ? saveColor : editColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                ),
                child: Text(
                  isEditing ? "Save" : "Edit",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
