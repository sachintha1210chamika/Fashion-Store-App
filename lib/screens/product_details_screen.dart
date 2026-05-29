import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String name;
  final String imagePath;
  final String price;
  final List<String> description;

  const ProductDetailsScreen({
    super.key,
    required this.name,
    required this.imagePath,
    required this.price,
    required this.description,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isSubmittingReview = false;

  // 🛒 Cart එකට එකතු කිරීමේ Function එක
  void _addToCart(BuildContext context) async {
    String uid = _auth.currentUser?.uid ?? 'guest';

    try {
      var cartRef = _firestore.collection('users').doc(uid).collection('cart');
      var existingItems = await cartRef
          .where('name', isEqualTo: widget.name)
          .get();

      if (existingItems.docs.isNotEmpty) {
        var doc = existingItems.docs.first;
        int currentQty = (doc.data())['qty'] ?? 1;
        await cartRef.doc(doc.id).update({'qty': currentQty + 1});
      } else {
        await cartRef.add({
          'name': widget.name,
          'image': widget.imagePath,
          'price': widget.price,
          'qty': 1,
        });
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.name} added to cart!'),
            backgroundColor: const Color(0xFF5C7EE6),
            duration: const Duration(seconds: 1),
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CartScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar('Error adding to cart: $e', Colors.red);
      }
    }
  }

  // 🎉 කමෙන්ට් එක සාර්ථකව වැටුණු බව පෙන්වන ලස්සන Dialog Box එක
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 60,
              ),
              const SizedBox(height: 15),
              const Text(
                "Thank You!",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Your review has been submitted successfully.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5C7EE6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 📝 කමෙන්ට් එක Firestore එකට සේව් කරන Function එක
  void _submitReview() async {
    String commentText = _commentController.text.trim();
    if (commentText.isEmpty) return;

    setState(() {
      _isSubmittingReview = true;
    });

    User? user = _auth.currentUser;
    String uid = user?.uid ?? 'guest';
    String userName = "Guest User";

    try {
      // යූසර්ගේ නම Firestore එකෙන් හොයාගන්නවා
      if (user != null) {
        var userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          userName = userDoc.data()?['name'] ?? "User";
        }
      }

      // කමෙන්ට් එක Firestore එකේ පොදු 'reviews' එකට සේව් කරනවා
      await _firestore.collection('reviews').add({
        'productName': widget.name,
        'userName': userName,
        'comment': commentText,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _commentController.clear();

      // 👈 කමෙන්ට් එක සාර්ථකව සේව් වුණාම අර ලස්සන Dialog එක පෙන්වනවා
      _showSuccessDialog();
    } catch (e) {
      _showSnackBar("Failed to submit review: $e", Colors.red);
    }

    setState(() {
      _isSubmittingReview = false;
    });
  }

  void _showSnackBar(String msg, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // පින්තූරය ඇති කොටස
            Container(
              height: 420,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F3F3),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: widget.imagePath.isEmpty
                      ? const Icon(Icons.image, size: 100, color: Colors.grey)
                      : (widget.imagePath.startsWith('http')
                            ? Image.network(
                                widget.imagePath,
                                fit: BoxFit.contain,
                                width: 260,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    },
                                errorBuilder: (c, e, s) => const Icon(
                                  Icons.broken_image,
                                  size: 100,
                                  color: Colors.grey,
                                ),
                              )
                            : Image.asset(
                                widget.imagePath,
                                fit: BoxFit.contain,
                                width: 260,
                                errorBuilder: (c, e, s) => const Icon(
                                  Icons.broken_image,
                                  size: 100,
                                  color: Colors.grey,
                                ),
                              )),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // නම
                  Text(
                    widget.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // මිල
                  Text(
                    widget.price,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5C7EE6),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // 🚚 1. පොදු විශේෂතා (Common Delivery & Trust Badges)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildCommonBadge(
                        Icons.local_shipping_outlined,
                        "Free Delivery",
                      ),
                      _buildCommonBadge(
                        Icons.assignment_return_outlined,
                        "7 Days Return",
                      ),
                      _buildCommonBadge(
                        Icons.verified_outlined,
                        "100% Genuine",
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Divider(color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 15),

                  // Product Details මාතෘකාව
                  const Text(
                    "Product details of",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),

                  // විස්තර ලැයිස්තුව
                  ...widget.description.map(
                    (detail) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "• ",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF5C7EE6),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              detail,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.4,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Divider(color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 15),

                  // 💬 2. කමෙන්ට් / රිවීව් ලියන කොටස (Review Section)
                  const Text(
                    "Customer Reviews",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 15),

                  // කමෙන්ට් එක ඇතුළත් කරන කොටුව
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: "Write a comment...",
                            hintStyle: const TextStyle(fontSize: 14),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF5C7EE6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _isSubmittingReview
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              icon: const Icon(
                                Icons.send,
                                color: Color(0xFF5C7EE6),
                              ),
                              onPressed: _submitReview,
                            ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 📜 3. මේ භාණ්ඩයට අදාළව දැනට දමා ඇති කමෙන්ට්ස් Firestore එකෙන් පෙන්වීම
                  StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('reviews')
                        .where('productName', isEqualTo: widget.name)
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      var docs = snapshot.data!.docs;
                      if (docs.isEmpty) {
                        return const Text(
                          "No reviews yet. Be the first to review!",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          var data = docs[index].data() as Map<String, dynamic>;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F9F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['userName'] ?? 'Anonymous',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data['comment'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Add to Cart බටන් එක
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _addToCart(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5C7EE6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Add to Cart",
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
          ],
        ),
      ),
    );
  }

  // 🛠️ පොදු ලේබල් (Badges) සෑදීමට උදව් වන පොඩි UI Widget එකක්
  Widget _buildCommonBadge(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFFE9F3FF),
          child: Icon(icon, color: const Color(0xFF5C7EE6), size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
