// lib/screens/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/asset.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime? fromDate;
  DateTime? toDate;
  String searchQuery = "";

  List<Map<String, dynamic>> _allAssets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  /// Fetch assets and prepare combined list with issue and return info
  Future<void> _fetchReports() async {
    try {
      final assets = await ApiService.instance.fetchAssets();
      final returnData = await ApiService.instance.fetchReturns();

      List<Map<String, dynamic>> combinedList = assets.map((asset) {
        return {
          "assetId": asset.assetId,
          "issueId": asset.lastIssue?['IssueId'],
          "name": asset.assetName,
          "category": asset.category ?? "",
          "status": asset.status ?? "Available",
          "issueDate": asset.lastIssue != null
              ? DateTime.parse(asset.lastIssue!['IssueDate']).toLocal()
              : null,
          "returnDate": null,
          "beneficiary": asset.lastIssue?['BeneficiaryName'] ?? "",
        };
      }).toList();

      for (var ret in returnData) {
        final int issueId = ret['IssueId'];
        final retDateRaw = ret['ReturnDate'];
        final retDate = retDateRaw != null
            ? DateTime.parse(retDateRaw.replaceFirst(' ', 'T'))
            : null;

        final index = combinedList.indexWhere((a) => a['issueId'] == issueId);
        if (index != -1) {
          combinedList[index]['status'] = "Returned";
          combinedList[index]['returnDate'] = retDate;
        }
      }

      setState(() {
        _allAssets = combinedList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint("Error fetching reports: $e");
    }
  }

  /// Open date picker and set from/to date
  Future<void> _pickDate({required bool isFrom}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }

  /// Filter assets by search query or date range
  List<Map<String, dynamic>> get filteredAssets {
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      return _allAssets.where((asset) {
        return asset["name"].toLowerCase().contains(query) ||
            asset["category"].toLowerCase().contains(query) ||
            asset["status"].toLowerCase().contains(query);
      }).toList();
    }

    if (fromDate == null || toDate == null) return [];

    return _allAssets.where((asset) {
      final issueDate = asset['issueDate'] as DateTime?;
      final returnDate = asset['returnDate'] as DateTime?;
      bool inRange = false;

      if (issueDate != null) {
        inRange =
            (issueDate.isAtSameMomentAs(fromDate!) ||
            issueDate.isAtSameMomentAs(toDate!) ||
            (issueDate.isAfter(fromDate!) && issueDate.isBefore(toDate!)));
      }

      if (!inRange && returnDate != null) {
        inRange =
            (returnDate.isAtSameMomentAs(fromDate!) ||
            returnDate.isAtSameMomentAs(toDate!) ||
            (returnDate.isAfter(fromDate!) && returnDate.isBefore(toDate!)));
      }

      return inRange;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat("dd-MM-yyyy");

    return Scaffold(
      appBar: AppBar(title: const Text("Reports")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // 🔍 Search Bar
                  TextField(
                    decoration: const InputDecoration(
                      hintText: "Search by name, category, or status",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        searchQuery = val;
                      });
                    },
                  ),

                  const SizedBox(height: 16), // Space between search & dates
                  // 📅 Date Pickers
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildDatePickerButton(
                          label: fromDate == null
                              ? "From Date"
                              : df.format(fromDate!),
                          onPressed: () => _pickDate(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDatePickerButton(
                          label: toDate == null
                              ? "To Date"
                              : df.format(toDate!),
                          onPressed: () => _pickDate(isFrom: false),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16), // Space before list

                  const Divider(),

                  // 📋 Asset List
                  Expanded(
                    child: filteredAssets.isEmpty
                        ? Center(
                            child: Text(
                              searchQuery.isNotEmpty
                                  ? "No matching assets found"
                                  : "Please select From and To dates to view reports",
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredAssets.length,
                            itemBuilder: (context, index) {
                              final asset = filteredAssets[index];
                              return _buildAssetCard(asset, df);
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  /// Reusable date picker button
  Widget _buildDatePickerButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.date_range),
      label: Text(label),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  /// Reusable asset card widget
  Widget _buildAssetCard(Map<String, dynamic> asset, DateFormat df) {
    final isIssued = asset["status"] == "Issued";
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(
          isIssued ? Icons.arrow_upward : Icons.arrow_downward,
          color: isIssued ? Colors.red : Colors.green,
        ),
        title: Text(asset["name"]),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Category: ${asset["category"]}"),
              Text("Status: ${asset["status"]}"),
              Text("Beneficiary: ${asset["beneficiary"]}"),
              Text(
                "Issued: ${asset["issueDate"] != null ? df.format(asset["issueDate"]) : "N/A"}",
              ),
              Text(
                "Returned: ${asset["returnDate"] != null ? df.format(asset["returnDate"]) : "N/A"}",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
