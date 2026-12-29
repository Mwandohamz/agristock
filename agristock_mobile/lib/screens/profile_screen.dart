import 'package:flutter/material.dart';
import '../demo_customer.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Text('KR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(DemoCustomer.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(DemoCustomer.phone, style: TextStyle(color: Colors.grey[600])),
                        Text(DemoCustomer.location, style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.storefront_outlined),
                  title: Text('Account type'),
                  subtitle: Text('Retailer'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('About this app'),
                  subtitle: Text('AgriStock demo — ASP.NET Core · Angular · Flutter'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Sign out'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Demo app — sign-in/out isn\'t wired up to real auth.')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
