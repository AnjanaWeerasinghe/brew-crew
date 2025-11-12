import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const CartScreen({super.key, required this.items});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _loading = false;

  double get total => widget.items.fold(0.0, (s, e) => s + ((e['product']['price'] as num?)?.toDouble() ?? 0) * (e['qty'] as int));

  Future<void> _placeOrder() async {
    setState(() => _loading = true);
    final user = AuthService().currentUser;
    final order = {
      'userId': user?.uid,
      'email': user?.email,
      'items': widget.items.map((e) => {'name': e['product']['name'], 'price': e['product']['price'], 'qty': e['qty']}).toList(),
      'total': total,
      'status': 'pending',
      'createdAt': DateTime.now(),
    };
    await FirestoreService().createOrder(order);
    setState(() => _loading = false);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Your Cart', style: GoogleFonts.openSans())),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: widget.items.length,
                itemBuilder: (context, i) {
                  final it = widget.items[i];
                  final p = it['product'];
                  return ListTile(
                    leading: const Icon(Icons.local_cafe, color: Colors.brown),
                    title: Text(p['name'] ?? ''),
                    subtitle: Text('Qty: ${it['qty']}  •  Price: ${(p['price'] ?? 0).toString()}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: GoogleFonts.openSans(fontSize: 18, fontWeight: FontWeight.w600)),
                Text('${total.toStringAsFixed(2)}', style: GoogleFonts.openSans(fontSize: 18)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading || widget.items.isEmpty ? null : _placeOrder,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                child: _loading ? const CircularProgressIndicator() : const Text('Place Order'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
