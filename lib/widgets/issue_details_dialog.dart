import 'package:flutter/material.dart';

class IssueDetailsDialog extends StatelessWidget {
  final Map<String, dynamic> issue;
  const IssueDetailsDialog({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Issue Details"),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: issue.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text("${e.key}: ${e.value ?? '-'}"),
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}
