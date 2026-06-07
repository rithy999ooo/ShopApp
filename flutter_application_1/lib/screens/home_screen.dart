import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/Additem_screen.dart';
import 'package:flutter_application_2/profile_screen.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../screens/cart_screen.dart';
import '../screens/login_screen.dart';
import '../screens/wishlist_screen.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool isDarkMode = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool isLoading = true;
  String? error;

  List<Product> products = [];
  List<Product> _localProducts = []; // ✅ products saved locally

  final List<String> _categories = [
    'All',
    'electronics',
    'jewelery',
    "men's clothing",
    "women's clothing",
  ];

  final List<String> bannerImages = [
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30',
    'https://images.unsplash.com/photo-1542291026-7eec264c27ff',
    'https://images.unsplash.com/photo-1441986300917-64674bd600d8',
  ];

  @override
  void initState() {
    super.initState();
    _loadLocalProducts(); // load saved products first
    loadProducts(); // then load from API
  }

  // ── Load local products from SharedPreferences ──────────────────────────
  Future<void> _loadLocalProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? stored = prefs.getString('local_products');
    if (stored != null) {
      final List decoded = jsonDecode(stored);
      setState(() {
        _localProducts = decoded
            .map(
              (json) => Product(
                id: json['id'].toString(),
                name: json['name'] ?? '',
                description: json['description'] ?? '',
                price: (json['price'] ?? 0.0).toDouble(),
                imageUrl: json['imageUrl'] ?? '',
                category: json['category'] ?? 'unknown',
                rating: 0.0,
                reviewCount: 0,
              ),
            )
            .toList();
      });
    }
  }

  // ── Save local products to SharedPreferences ─────────────────────────────
  Future<void> _saveLocalProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _localProducts
          .map(
            (p) => {
              'id': p.id,
              'name': p.name,
              'description': p.description,
              'price': p.price,
              'imageUrl': p.imageUrl,
              'category': p.category,
            },
          )
          .toList(),
    );
    await prefs.setString('local_products', encoded);
  }

  // ── Load from API ─────────────────────────────────────────────────────────
  Future<void> loadProducts() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products'),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          products = data.map((json) {
            final rating = json['rating'] ?? {};
            return Product(
              id: json['id'].toString(),
              name: json['title'] ?? '',
              description: json['description'] ?? '',
              price: (json['price'] ?? 0).toDouble(),
              imageUrl: json['image'] ?? '',
              category: json['category'] ?? 'unknown',
              rating: (rating['rate'] ?? 0).toDouble(),
              reviewCount: (rating['count'] ?? 0) as int,
            );
          }).toList();
          isLoading = false;
          error = null;
        });
      } else {
        setState(() {
          isLoading = false;
          error = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        error = "Failed to load products";
      });
      debugPrint("API ERROR: $e");
    }
  }

  // ── All products = local (new) + API ─────────────────────────────────────
  List<Product> get _allProducts => [..._localProducts, ...products];

  List<Product> get _filteredProducts {
    return _allProducts.where((p) {
      final matchCat =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchSearch =
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchCat && matchSearch;
    }).toList();
  }

  // ── Bottom Nav ────────────────────────────────────────────────────────────
  void _onNavTap(int index) {
    if (index == 1) {
      Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(builder: (_) => const AddItemScreen()),
      ).then((newProduct) {
        if (newProduct != null) {
          final p = Product(
            id: newProduct['id'].toString(),
            name: newProduct['title'] ?? '',
            description: newProduct['description'] ?? '',
            price: (newProduct['price'] ?? 0.0).toDouble(),
            imageUrl: newProduct['image'] ?? '',
            category: newProduct['category'] ?? 'unknown',
            rating: 0.0,
            reviewCount: 0,
          );
          setState(() => _localProducts.insert(0, p));
          _saveLocalProducts(); // ✅ persist
        }
      });
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    } else {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    final Color bgColor = isDarkMode
        ? Colors.grey.shade900
        : const Color(0xFFF8F9FA);
    final Color cardColor = isDarkMode ? Colors.grey.shade800 : Colors.white;
    final Color textPrimary = isDarkMode ? Colors.white : Colors.black;
    final Color textSecondary = isDarkMode
        ? Colors.white70
        : Colors.grey.shade600;
    final Color iconColor = isDarkMode ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Add Item',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // HEADER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.isLoggedIn
                                ? 'Hello, ${auth.userName} 👋'
                                : 'Hello, Guest 👋',
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Find Your Style',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isDarkMode ? Icons.light_mode : Icons.dark_mode,
                        color: isDarkMode ? Colors.yellow : Colors.black87,
                      ),
                      onPressed: () => setState(() => isDarkMode = !isDarkMode),
                    ),
                    IconButton(
                      icon: Icon(Icons.favorite_border, color: iconColor),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WishlistScreen(),
                        ),
                      ),
                    ),
                    Stack(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.shopping_bag_outlined,
                            color: iconColor,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CartScreen(),
                            ),
                          ),
                        ),
                        if (cart.itemCount > 0)
                          Positioned(
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${cart.itemCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    // ✅ Refresh button
                    IconButton(
                      icon: Icon(Icons.refresh, color: iconColor),
                      onPressed: loadProducts,
                      tooltip: 'Refresh',
                    ),
                    IconButton(
                      icon: Icon(
                        auth.isLoggedIn ? Icons.logout : Icons.menu_outlined,
                        color: iconColor,
                      ),
                      onPressed: () {
                        if (auth.isLoggedIn) {
                          auth.logout();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // BANNER
            SliverToBoxAdapter(
              child: CarouselSlider(
                options: CarouselOptions(
                  height: 180,
                  autoPlay: true,
                  enlargeCenterPage: true,
                ),
                items: bannerImages.map((image) {
                  return Container(
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: NetworkImage(image),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // SEARCH
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  style: TextStyle(color: textPrimary),
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: TextStyle(color: textSecondary),
                    prefixIcon: Icon(Icons.search, color: textSecondary),
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // CATEGORIES
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = cat == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary
                              : cardColor,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: selected ? Colors.white : textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // ERROR / LOADING / PRODUCTS
            if (error != null)
              SliverToBoxAdapter(
                child: Center(
                  child: Text(error!, style: TextStyle(color: textPrimary)),
                ),
              )
            else if (isLoading)
              const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        ProductCard(product: _filteredProducts[index]),
                    childCount: _filteredProducts.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}
