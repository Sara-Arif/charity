// lib/screens/home_screen.dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: true, // Centered title is more standard in many apps
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildMenuButton(
                context,
                label: 'Asset Items',
                routeName: '/assets',
              ),
              const SizedBox(height: 16),
              _buildMenuButton(
                context,
                label: 'Reports',
                routeName: '/reports',
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable button builder for home screen menu
  Widget _buildMenuButton(
    BuildContext context, {
    required String label,
    required String routeName,
  }) {
    return SizedBox(
      width: double.infinity, // Full width button
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, routeName),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16),
        ),
        child: Text(label),
      ),
    );
  }
}
