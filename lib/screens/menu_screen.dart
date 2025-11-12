import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _auth = AuthService();
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final role = await _auth.getUserRole(user.uid);
    if (mounted) setState(() => _role = role ?? 'customer');
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: Text('Brew Crew', style: GoogleFonts.openSans())),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome', style: GoogleFonts.pacifico(fontSize: 36, color: Colors.brown)),
            const SizedBox(height: 24),
            if (_role == 'owner') ...[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomeScreen()));
                },
                icon: const Icon(Icons.store),
                label: const Text('Manage Menu'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: Colors.brown),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomeScreen()));
                },
                icon: const Icon(Icons.shopping_bag),
                label: const Text('View Orders'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomeScreen()));
                },
                icon: const Icon(Icons.local_cafe),
                label: const Text('Order Coffee'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: Colors.brown),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomeScreen()));
                },
                icon: const Icon(Icons.history),
                label: const Text('My Orders'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
