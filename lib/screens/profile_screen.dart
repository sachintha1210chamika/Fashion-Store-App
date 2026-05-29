import 'dart:convert'; // Base64 පරිවර්තනය සඳහා
import 'dart:typed_data'; // Base64 පින්තූරය මතකයෙන් කියවීමට (Uint8List)
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'Order_History_Screen.dart';
import 'login_screen.dart';
import 'address_screen.dart';
import 'account_settings_screen.dart'; 
import 'support_screen.dart'; // 👈 Import එක නිවැරදිව සකස් කළා

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _displayName = "Guest User";
  String _displayEmail = ""; 
  String? _photoUrl; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      _displayEmail = user.email ?? "";

      try {
        var userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          setState(() {
            _displayName = userDoc.data()?['name'] ?? "Guest User";
            _photoUrl = userDoc.data()?['profilePic']; 
          });
        }
      } catch (e) {
        debugPrint("Error loading data: $e");
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _pickAndSaveImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 40, 
    );

    if (image != null) {
      setState(() {
        _isLoading = true;
      });

      User? user = _auth.currentUser;
      if (user != null) {
        try {
          final bytes = await image.readAsBytes();
          String base64Image = base64Encode(bytes);

          await _firestore.collection('users').doc(user.uid).set({
            'profilePic': base64Image,
          }, SetOptions(merge: true));

          _loadUserData(); 
          _showSnackBar("Profile picture updated!", Colors.green);
        } catch (e) {
          _showSnackBar("Failed to upload image", Colors.red);
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _editNameDialog() {
    TextEditingController nameController = TextEditingController(
      text: _displayName,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Name"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: "Enter your name",
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFE9F3FF)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C93E6),
            ),
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                User? user = _auth.currentUser;
                if (user != null) {
                  await _firestore.collection('users').doc(user.uid).set({
                    'name': nameController.text.trim(),
                  }, SetOptions(merge: true));

                  if (context.mounted) Navigator.pop(context);
                  _loadUserData();
                  _showSnackBar("Name updated!", Colors.green);
                }
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFE9F3FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(bottom: 30),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9F3FF),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickAndSaveImage,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey[300],
                              backgroundImage: _getProfileImage(),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: const Color(0xFF6C93E6),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _editNameDialog,
                            child: const Icon(
                              Icons.edit,
                              size: 18,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      if (_displayEmail.isNotEmpty)
                        Text(
                          _displayEmail,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _profileMenuItem(
                          Icons.shopping_bag_outlined,
                          "My Orders",
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OrderHistoryScreen(),
                              ),
                            );
                          },
                        ),
                        _profileMenuItem(
                          Icons.location_on_outlined,
                          "Shipping Address",
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddressScreen(),
                              ),
                            );
                          },
                        ),
                        _profileMenuItem(Icons.settings_outlined, "Settings", () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AccountSettingsScreen(),
                            ),
                          ).then((_) {
                            _loadUserData();
                          });
                        }),
                        _profileMenuItem(
                          Icons.help_outline,
                          "Help & Support",
                          () {
                            // 👈 මෙතන තිබ්බ Comment එක අයින් කරලා Navigation එක Active කරා
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SupportScreen(),
                              ),
                            );
                          },
                        ),
                        _profileMenuItem(
                          Icons.logout,
                          "Logout",
                          _logout,
                          textColor: Colors.red,
                          iconColor: Colors.red,
                        ),
                        const SizedBox(height: 20), 
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _profileMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color textColor = Colors.black,
    Color iconColor = Colors.black,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          leading: Icon(icon, color: iconColor),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              color: textColor,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey,
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),
      ],
    );
  }
}