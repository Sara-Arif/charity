import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';

class ReturnDialog extends StatefulWidget {
  final int issueId;
  const ReturnDialog({super.key, required this.issueId});

  @override
  State<ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<ReturnDialog> {
  final _returnedBy = TextEditingController();
  final _mobile = TextEditingController();
  final _remarks = TextEditingController();
  bool _loading = false;

  int? _receivedBy; // current logged-in user ID

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _receivedBy = prefs.getInt('user_id'); // get current user ID
    });
  }

  Future<void> _submit() async {
    if (_receivedBy == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not logged in!')));
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await ApiService.instance.returnAsset(
        issueId: widget.issueId,
        returnedBy: _returnedBy.text,
        mobileNo: _mobile.text,
        receivedBy: _receivedBy!, // current logged-in user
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
      title: const Text('Return Asset'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show Issue ID (read-only)
            TextField(
              controller: TextEditingController(
                text: widget.issueId.toString(),
              ),
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Issue ID'),
            ),
            const SizedBox(height: 8),
            // Show Received By (read-only)
            TextField(
              controller: TextEditingController(
                text: _receivedBy?.toString() ?? 'Loading...',
              ),
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Received By (User ID)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _returnedBy,
              decoration: const InputDecoration(labelText: 'Returned By'),
            ),
            TextField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Mobile No'),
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
