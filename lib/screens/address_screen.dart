import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _addressController = TextEditingController();
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentAddress();
  }

  // 📥 Firestore එකෙන් දැනට තියෙන Address එක කියවා ගැනීම
  void _loadCurrentAddress() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        var userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          setState(() {
            _addressController.text = userDoc.data()?['address'] ?? "";
          });
        }
      } catch (e) {
        debugPrint("Error loading address: $e");
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  // 💾 අලුත් Address එක Firestore එකට සේව් කිරීම (Merge සක්‍රීයයි)
  void _saveAddress() async {
    if (_addressController.text.trim().isEmpty) {
      _showSnackBar("Please enter your address!", Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestore.collection('users').doc(user.uid).set({
          'address': _addressController.text.trim(),
        }, SetOptions(merge: true));

        _showSnackBar("Shipping Address updated successfully!", Colors.green);
        if (mounted) Navigator.pop(context); // සේව් වුණාට පස්සේ ආපහු Profile එකට යනවා
      } catch (e) {
        _showSnackBar("Failed to save address", Colors.red);
      }
    }

    setState(() {
      _isLoading = false;
    });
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
    _addressController.dispose();
    super.dispose();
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
          "Shipping Address",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Default delivery address:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 15),
                  
                  // ලිපිනය ටයිප් කිරීමට TextField එක
                  TextField(
                    controller: _addressController,
                    maxLines: 4, 
                    decoration: InputDecoration(
                      hintText: "Type your house number, street, and city here...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Color(0xFF6C93E6), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // 💾 Save Button එක
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C93E6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _saveAddress,
                      child: const Text(
                        "Save Address",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}