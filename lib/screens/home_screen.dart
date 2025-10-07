import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  StreamSubscription? _productsSub;
  List<Map<String, dynamic>> _products = [];
  int _cartCount = 0;
  String _role = 'customer';

  void _addToCart() {
    setState(() => _cartCount++);
  }

  Future<void> _loadRoleAndProducts() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final role = await _auth.getUserRole(user.uid);
    setState(() => _role = role ?? 'customer');
    // Subscribe to products
    _productsSub = FirestoreService().productsStream().listen((snap) {
      final list = snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
      setState(() => _products = list);
    });
  }

  Future<void> _showAddProductDialog() async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
              if (name.isEmpty) return;
              await FirestoreService().createProduct({'name': name, 'price': price, 'createdAt': FieldValue.serverTimestamp()});
              messenger.showSnackBar(const SnackBar(content: Text('Product added')));
              navigator.pop(true);
            },
            child: const Text('Add'),
          )
        ],
      ),
    );
    if (result == true) {
      // done
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    // If role not loaded, show a loading indicator
    if (user != null && _role.isEmpty) {
      _loadRoleAndProducts();
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.brown,
        title: Text('Brew Crew', style: GoogleFonts.openSans()),
        actions: [
          if (_cartCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(child: Text('Cart ($_cartCount)')),
            ),
          if (_role == 'owner')
            IconButton(onPressed: _showAddProductDialog, icon: const Icon(Icons.add)),
          IconButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await _auth.signOut();
              if (mounted) navigator.popUntil((r) => r.isFirst);
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFF3E9DC), Color(0xFFF7F1E6)]),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text('Welcome ${user?.email ?? 'Guest'}', style: GoogleFonts.openSans(fontSize: 18)),
              const SizedBox(height: 8),
              Text('Best coffee in town', style: GoogleFonts.pacifico(fontSize: 26, color: Colors.brown)),
              const SizedBox(height: 16),
              if (_role == 'owner')
                Expanded(
                  child: ListView.builder(
                    itemCount: _products.length,
                    itemBuilder: (context, i) {
                      final p = _products[i];
                      return ListTile(
                        leading: const Icon(Icons.local_cafe, color: Colors.brown),
                        title: Text(p['name'] ?? ''),
                        subtitle: Text('${(p['price'] ?? 0).toString()}'),
                        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () {/* TODO delete */}),
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85),
                    itemCount: _products.length,
                    itemBuilder: (context, i) {
                      final p = _products[i];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(color: Colors.brown[50], borderRadius: BorderRadius.circular(8)),
                                  child: const Center(child: Icon(Icons.local_cafe, size: 48, color: Colors.brown)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(p['name'] as String? ?? '', style: GoogleFonts.openSans(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('${(p['price'] as num?)?.toStringAsFixed(2) ?? '0.00'}', style: GoogleFonts.openSans(fontSize: 14, color: Colors.grey[700])),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _addToCart,
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                                  child: const Text('Add to cart'),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    _productsSub?.cancel();
    super.dispose();
  }
}
