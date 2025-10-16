// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _fullname = TextEditingController();
  final TextEditingController _mobile = TextEditingController();
  final TextEditingController _otherDesignation = TextEditingController();
  final TextEditingController _password = TextEditingController();

  String? _selectedDesignation; // "Manager", "Accountant", "Other"
  String? _selectedUserType; // "Admin", "Staff"
  bool _loading = false;

  Future<void> _doRegister() async {
    final username = _username.text.trim();
    final fullname = _fullname.text.trim();
    final mobile = _mobile.text.trim();
    final password = _password.text;
    String? designation = _selectedDesignation;
    if (_selectedDesignation == "Other") {
      designation = _otherDesignation.text.trim();
    }
    final usertype = _selectedUserType;

    if (username.isEmpty ||
        password.isEmpty ||
        fullname.isEmpty ||
        designation == null ||
        usertype == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await ApiService.instance.registerUser(
        username: username,
        password: password,
        fullname: fullname,
        mobile: mobile.isEmpty ? null : mobile,
        designation: designation,
        usertype: usertype,
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${response.data}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildDesignationOptions() {
    const options = ["Manager", "Accountant", "Other"];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Designation *',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...options.map((option) {
          return RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: _selectedDesignation,
            onChanged: (value) {
              setState(() => _selectedDesignation = value);
            },
          );
        }).toList(),
        if (_selectedDesignation == "Other")
          TextField(
            controller: _otherDesignation,
            decoration: const InputDecoration(
              labelText: 'Enter designation',
              border: OutlineInputBorder(),
            ),
          ),
      ],
    );
  }

  Widget _buildUserTypeOptions() {
    const options = ["Admin", "Staff"];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'User Type *',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        ...options.map((option) {
          return RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: _selectedUserType,
            onChanged: (value) {
              setState(() => _selectedUserType = value);
            },
          );
        }).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text('Register')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Create Account",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Username
                  TextField(
                    controller: _username,
                    decoration: InputDecoration(
                      labelText: 'Username *',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Full Name
                  TextField(
                    controller: _fullname,
                    decoration: InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: const Icon(Icons.badge),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mobile
                  TextField(
                    controller: _mobile,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Mobile No',
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Designation
                  _buildDesignationOptions(),
                  const SizedBox(height: 16),

                  // User Type
                  _buildUserTypeOptions(),
                  const SizedBox(height: 16),

                  // Password
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password *',
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Register Button
                  _loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _doRegister,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Register'),
                        ),
                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text('Already have an account? Login here →'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
