
class CartItem {
  final String name;
  final String image;
  final String price;
  final List<String> description; 
  int qty;

  CartItem({
    required this.name,
    required this.image,
    required this.price,
    required this.description,
    this.qty = 1,
  });
}