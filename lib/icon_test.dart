import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: IconTest()));
}

class IconTest extends StatelessWidget {
  const IconTest({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Icon Test')),
      body: const Center(
        child: Icon(Icons.search, size: 60, color: Colors.blue),
      ),
    );
  }
}
