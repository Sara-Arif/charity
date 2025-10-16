import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen> {
  @override
  void initState() {
    super.initState();
    _checkBaseUrl();
  }

  Future<void> _checkBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(
      "baseUrl",
    ); // ✅ match ApiService + BaseUrlScreen

    if (url == null || url.isEmpty) {
      Navigator.pushReplacementNamed(context, '/base_url');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
