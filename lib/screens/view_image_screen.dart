// lib/screens/view_image_screen.dart
import 'package:flutter/material.dart';

class ViewImageScreen extends StatelessWidget {
  const ViewImageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final String imageUrl =
        ModalRoute.of(context)!.settings.arguments as String? ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Image')),
      body: Center(
        child: imageUrl.isEmpty
            ? const Text('No image')
            : Image.network(imageUrl),
      ),
    );
  }
}
