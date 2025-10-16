// lib/widgets/issue_dialog.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';

class IssueDialog extends StatefulWidget {
  final int assetId;
  const IssueDialog({super.key, required this.assetId});

  @override
  State<IssueDialog> createState() => _IssueDialogState();
}

class _IssueDialogState extends State<IssueDialog> {
  final _beneficiary = TextEditingController();
  final _address = TextEditingController();
  final _mobile = TextEditingController();
  final _client = TextEditingController();
  final _referencedBy = TextEditingController();
  final _remarks = TextEditingController();
  bool _loading = false;

  int? _issuedBy; // will hold current logged in user id

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    // Example: fetching from SharedPreferences (set when user logged in)
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _issuedBy = prefs.getInt('user_id');
    });
  }

  Future<void> _submit() async {
    if (_issuedBy == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not logged in!')));
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await ApiService.instance.issueAsset(
        assetId: widget.assetId,
        beneficiaryName: _beneficiary.text,
        address: _address.text,
        mobileNo: _mobile.text,
        clientName: _client.text,
        referencedBy: _referencedBy.text,
        issuedBy: _issuedBy!, // pass current logged in user ID
        remarks: _remarks.text,
      );

      Navigator.pop(context, response);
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
    return AlertDialog(
      title: const Text('Issue Asset'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show Asset ID (read-only)
            TextField(
              controller: TextEditingController(
                text: widget.assetId.toString(),
              ),
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Asset ID'),
            ),
            // Show Issued By (read-only, loaded from backend/local storage)
            TextField(
              controller: TextEditingController(
                text: _issuedBy?.toString() ?? 'Loading...',
              ),
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Issued By (User ID)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _beneficiary,
              decoration: const InputDecoration(labelText: 'Beneficiary Name'),
            ),
            TextField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            TextField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Mobile No'),
            ),
            TextField(
              controller: _client,
              decoration: const InputDecoration(labelText: 'Client Name'),
            ),
            TextField(
              controller: _referencedBy,
              decoration: const InputDecoration(labelText: 'Referenced By'),
            ),
            TextField(
              controller: _remarks,
              decoration: const InputDecoration(labelText: 'Remarks'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        _loading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _submit, child: const Text('Submit')),
      ],
    );
  }
}
