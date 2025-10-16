import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({super.key});

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  XFile? _image;
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _assetNameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  bool _loading = false;

  // Pick image from gallery
  Future<void> pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (!mounted) return;
    if (pickedFile != null) {
      setState(() {
        _image = pickedFile;
      });
    }
  }

  // Upload asset to backend
  Future<void> _submit() async {
    final assetName = _assetNameController.text.trim();
    final category = _categoryController.text.trim();

    if (assetName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Asset Name is required')));
      return;
    }

    if (_image == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an image')));
      return;
    }

    setState(() => _loading = true);

    try {
      // Always send CreatedDate in UTC to backend
      final nowUtc = DateTime.now().toUtc();

      final response = await ApiService.instance.uploadAssetWithData(
        filePath: _image!.path,
        data: {
          "AssetName": assetName,
          "Category": category.isEmpty ? null : category,
          "CreatedDate": nowUtc.toIso8601String(), // 👈 send UTC
        },
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Asset added successfully'),
        ),
      );

      Navigator.pop(context, true); // go back to asset list and refresh
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Asset")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _image != null
                  ? Image.file(
                      File(_image!.path),
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                  : const Text("No image selected"),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: pickImage,
                child: const Text("Pick Image"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _assetNameController,
                decoration: const InputDecoration(
                  labelText: "Asset Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.add, size: 24),
                          SizedBox(width: 8),
                          Text("Add Asset"),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
