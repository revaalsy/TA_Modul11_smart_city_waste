
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_navigation.dart';
import 'dashboard_screen.dart';
import 'waste_list_screen.dart';
import 'waste_form_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  int _refreshKey = 0;

  final _authService = AuthService();

  void _openAddForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WasteFormScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() => _refreshKey++);
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        refreshKey: _refreshKey,
        onAdd: _openAddForm,
      ),
      WasteListScreen(
        refreshKey: _refreshKey,
        onChanged: () => setState(() => _refreshKey++),
      ),
      _buildProfile(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.recycling, color: Color(0xFF087A3C)),
            SizedBox(width: 8),
            Text(
              'smartwaste',
              style: TextStyle(
                color: Color(0xFF075B32),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: const [
          Icon(Icons.notifications_none),
          SizedBox(width: 18),
        ],
      ),

      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),

      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: _openAddForm,
              backgroundColor: const Color(0xFF087A3C),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,

      bottomNavigationBar: SmartWasteNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }

  Widget _buildProfile() {
    final user = _authService.currentUser;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFFE4F3E6),
              child: Icon(
                Icons.person,
                size: 50,
                color: Color(0xFF087A3C),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Profil Pengguna',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
            const SizedBox(height: 8),
            Text(user?.email ?? '-'),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
