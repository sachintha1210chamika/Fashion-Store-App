import 'dart:convert'; // Base64 පරිවර්තනය සඳහා
import 'dart:typed_data'; // Base64 පින්තූරය මතකයෙන් කියවීමට (Uint8List)
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✍️ දත්ත ඇතුළත් කිරීමට සහ ලබා ගැනීමට Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();

  String? _photoUrl; // Firestore එකෙන් එන Base64 පින්තූරය තබා ගැනීමට
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // 📥 Firestore එකෙන් දැනට තියෙන User දත්ත කියවා ගැනීම
  void _loadUserData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      // Auth එකේ තියෙන Email එක default විදිහට ගන්නවා
      _emailController.text = user.email ?? "";

      try {
        var userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          var data = userDoc.data()!;
          setState(() {
            _nameController.text = data['name'] ?? "";
            // Firestore එකේ වෙනම email එකක් තියෙනවා නම් එය controller එකට දානවා
            if (data['email'] != null) {
              _emailController.text = data['email'];
            }
            _phoneController.text = data['phone'] ?? "";
            _dobController.text = data['dob'] ?? "";
            _genderController.text = data['gender'] ?? "";
            _photoUrl = data['profilePic']; // Profile පින්තූරයේ කෝඩ් එක
          });
        }
      } catch (e) {
        debugPrint("Error loading settings data: $e");
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  // 💾 වෙනස් කළ දත්ත සියල්ල Firestore එකට සේව් කිරීම
  void _saveAccountSettings() async {
    setState(() {
      _isLoading = true;
    });

    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'dob': _dobController.text.trim(),
          'gender': _genderController.text.trim(),
        }, SetOptions(merge: true));

        _showSnackBar("Account settings updated successfully!", Colors.green);
        if (mounted)
          Navigator.pop(context); // සේව් වුණාට පස්සේ කලින් පිටුවට යනවා
      } catch (e) {
        _showSnackBar("Failed to update settings", Colors.red);
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  // 🛠️ Base64 එක ImageProvider එකක් බවට හරවන Function එක
  ImageProvider _getProfileImage() {
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      try {
        String cleanBase64 = _photoUrl!;
        if (cleanBase64.contains(',')) {
          cleanBase64 = cleanBase64.split(',')[1];
        }
        Uint8List bytes = base64Decode(cleanBase64);
        return MemoryImage(bytes);
      } catch (e) {
        debugPrint("Error decoding base64 image: $e");
      }
    }
    return const AssetImage('assets/images/fashion.png');
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Account Setting",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                children: [
                  // Profile Picture (කලින් සේව් කරපු පින්තූරය මෙතනට පෙන්වයි)
                  Center(
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: _getProfileImage(),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Form Fields (දත්ත Controllers සම්බන්ධ කර ඇත)
                  _buildTextField("Full Name", _nameController),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Email Address",
                    _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Phone Number",
                    _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Date of Birth",
                    _dobController,
                    hint: "YYYY-MM-DD",
                  ),
                  const SizedBox(height: 16),
                  _buildTextField("Gender", _genderController),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveAccountSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5A75EA),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Save Change",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade300,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF5A75EA),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
