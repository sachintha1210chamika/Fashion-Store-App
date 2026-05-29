import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import '../payment/visa.dart';
import '../payment/master.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String deliveryMethod = "Standard";

  // 1. 🛠️ පරිශීලකයා ඇතුළත් කරන දත්ත ලබා ගැනීමට Controllers නිර්මාණය කිරීම
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController =
      TextEditingController(); // 👈 අලුතින් එක්කල Phone Controller එක

  // 🛠️ Firestore එකෙන් Cart එක Orders එකට මාරු කර Cart එක Clear කිරීමේ Logic එක
  void _confirmOrder() async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    String uid = auth.currentUser?.uid ?? 'guest';

    // 2. ⚡ Text fields හිස්ද කියා පරීක්ෂා කිරීම (Phone Field එකත් මෙතනට එකතු කරා)
    if (_addressController.text.isEmpty ||
        _firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      _showSnackBar("Please fill in all fields!", Colors.red);
      return;
    }

    // Loading ඩයලොග් එකක් පෙන්වීම (ඩේටා සේව් වෙනකන් බලා සිටීමට)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      var cartRef = firestore.collection('users').doc(uid).collection('cart');
      var orderRef = firestore
          .collection('users')
          .doc(uid)
          .collection('orders');

      // 3. Cart එකේ තියෙන බඩු ටික මුලින්ම කියවා ගැනීම
      var cartSnapshot = await cartRef.get();

      if (cartSnapshot.docs.isEmpty) {
        if (mounted) Navigator.pop(context); // Loading එක අයින් කරන්න
        _showSnackBar("Your cart is empty!", Colors.red);
        return;
      }

      // 4. කාර්ට් එකේ තියෙන බඩු ලැයිස්තුවක් (List) ලෙස සකස් කරගැනීම
      List<Map<String, dynamic>> orderItems = [];
      for (var doc in cartSnapshot.docs) {
        orderItems.add(doc.data());
      }

      // Batch එකක් පාවිච්ចි කරලා එක පාර සේරම වැඩ ටික කරමු (Performance හොඳ වෙන්න)
      WriteBatch batch = firestore.batch();

      // 5. 📂 එකම Order Document එකක් සාදා ඒ තුළට Address, Names, Phone සහ Items සේරම ඇතුළත් කිරීම
      var newOrderDoc = orderRef.doc();
      batch.set(newOrderDoc, {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text
            .trim(), // 👈 මෙතනින් Phone Number එක Database එකට සේව් වෙනවා
        'deliveryMethod': deliveryMethod,
        'items': orderItems,
        'orderDate': FieldValue.serverTimestamp(),
        'status': 'Pending',
      });

      // 6. 🔥 Cart එකේ තියෙන Documents සේරම Delete කිරීමට Batch එකට එකතු කිරීම
      for (var doc in cartSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Batch එක Run කර Firestore එකට Commit කිරීම
      await batch.commit();

      if (!mounted) return;
      Navigator.pop(context); // Loading එක පස්සේ අයින් කරන්න

      // සාර්ථකයි කියලා Success Popup එක පෙන්වීම
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
          content: const Text(
            "Success!\nYour order has been placed successfully.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text(
                  "OK",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context); // Loading එක අයින් කරන්න
      _showSnackBar("Order failed: $e", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
    }
  }

  @override
  void dispose() {
    // Memory leaks මඟහරවා ගැනීමට controllers අයින් කිරීම
    _addressController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController
        .dispose(); // 👈 Phone controller එකත් මකලා දැම්මා memory ඉතුරු වෙන්න
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Checkout",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              "Shipping Address",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // 7. 🛠️ නිවැරදිව Controllers එක් එක් Text Field එකට සම්බන්ධ කිරීම
            _buildTextField(
              "Personal Address",
              _addressController,
              isPhone: false,
            ),
            const SizedBox(height: 15),
            _buildTextField("First Name", _firstNameController, isPhone: false),
            const SizedBox(height: 15),
            _buildTextField("Last Name", _lastNameController, isPhone: false),
            const SizedBox(height: 15),
            // 👈 මෙන්න අලුතින් එකතු කරපු Phone Number Text Field එක
            _buildTextField("Phone Number", _phoneController, isPhone: true),

            const SizedBox(height: 30),
            const Text(
              "Delivery Method",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _buildDeliveryBtn("Standard"),
                const SizedBox(width: 15),
                _buildDeliveryBtn("Express"),
              ],
            ),

            const SizedBox(height: 30),
            const Text(
              "Payment Method",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VisaScreen(),
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/visa.png',
                    width: 60,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.credit_card, size: 40),
                  ),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MasterScreen(),
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/master.png',
                    width: 60,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.credit_card, size: 40),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5C7EE6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _confirmOrder,
                child: const Text(
                  "Confirm Order",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 8. 🛠️ Phone Number එකක් නම් Number Pad එක එන්න මෙතඩ් එක පොඩ්ඩක් වෙනස් කරා
  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    required bool isPhone,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isPhone
          ? TextInputType.phone
          : TextInputType.text, // 👈 Phone නම් Number Pad එක විතරක් පෙන්වයි
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
    );
  }

  Widget _buildDeliveryBtn(String type) {
    bool isSelected = deliveryMethod == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => deliveryMethod = type),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5C7EE6) : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              type,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
