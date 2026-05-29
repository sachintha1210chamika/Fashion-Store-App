import 'package:flutter/material.dart';
import 'product_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<Map<String, dynamic>> allProducts = [
    {
      'img': 'assets/images/white_tshirt.png',
      'name': 'White T-Shirt',
      'price': 'Rs 2500.00',
      'category': 'Fashion'
    },
    {
      'img': 'assets/images/black_tshirt.png',
      'name': 'Black T-Shirt',
      'price': 'Rs 3000.00',
      'category': 'Fashion'
    },
    {
      'img': 'assets/images/frock.png',
      'name': 'Ladies Frock',
      'price': 'Rs 4500.00',
      'category': 'Fashion'
    },
    {
      'img': 'assets/images/shoes.png',
      'name': 'Casual Shoes',
      'price': 'Rs 5000.00',
      'category': 'Fashion'
    },
    {
      'img': 'assets/images/sofa.png',
      'name': 'Modern Sofa',
      'price': 'Rs 45000.00',
      'category': 'Home'
    },
    {
      'img': 'assets/images/table.png',
      'name': 'Work Table',
      'price': 'Rs 12000.00',
      'category': 'Home'
    },
    {
      'img': 'assets/images/i_phone.png',
      'name': 'iPhone 15 Pro Max',
      'price': 'Rs 450,000.00',
      'category': 'Tech'
    },
    {
      'img': 'assets/images/laptop.png',
      'name': 'MacBook Air M2',
      'price': 'Rs 320,000.00',
      'category': 'Tech'
    },
    {
      'img': 'assets/images/smart_watch.png',
      'name': 'Apple Watch Ultra',
      'price': 'Rs 120,000.00',
      'category': 'Tech'
    },
  ];

  List<Map<String, dynamic>> filteredProducts = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredProducts = allProducts;
  }

  void _filterProducts(String query) {
    setState(() {
      filteredProducts = allProducts
          .where((product) =>
              product['name'].toLowerCase().contains(query.toLowerCase()) ||
              product['category'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          onChanged: _filterProducts,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search products...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
      ),
      body: Column(
        children: [
          const Divider(height: 1),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(
                    child: Text(
                      'No products found',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailsScreen(
                                name: product['name'],
                                imagePath: product['img'],
                                price: product['price'],
                                description: [
                                  "High-quality premium material",
                                  "Modern design for ${product['category']}",
                                  "Best value for money"
                                ],
                              ),
                            ),
                          );
                        },
                        leading: Container(
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3F3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(product['img'], fit: BoxFit.contain),
                        ),
                        title: Text(
                          product['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          product['category'],
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        trailing: Text(
                          product['price'],
                          style: const TextStyle(
                            color: Color(0xFF5C7EE6),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
