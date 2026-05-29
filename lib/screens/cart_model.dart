class CartItem {
  final String id; // Firestore ලේඛන හඳුනාගැනීමට (Document ID)
  final String name;
  final String image;
  final String price;
  int qty;

  CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.qty = 1,
  });

  // Firestore එකෙන් එන ඩේටා CartItem එකක් බවට පත් කිරීමට
  factory CartItem.fromMap(String docId, Map<String, dynamic> map) {
    return CartItem(
      id: docId,
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      price: map['price'] ?? '0.0',
      qty: map['qty'] ?? 1,
    );
  }

  // අපේ CartItem එක Firestore එකට යැවිය හැකි Map එකක් බවට පත් කිරීමට
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image': image,
      'price': price,
      'qty': qty,
    };
  }
}