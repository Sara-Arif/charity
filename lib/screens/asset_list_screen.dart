import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../services/api_service.dart';
import '../widgets/issue_dialog.dart';
import '../widgets/return_dialog.dart';
import '../widgets/issue_details_dialog.dart';

class AssetListScreen extends StatefulWidget {
  const AssetListScreen({super.key});

  @override
  State<AssetListScreen> createState() => _AssetListScreenState();
}

class _AssetListScreenState extends State<AssetListScreen> {
  Future<List<Asset>> _futureAssets = Future.value([]);
  List<Asset> _allAssets = []; // store fetched assets for search
  List<Asset> _filteredAssets = []; // store filtered results

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  // Async-safe refresh function
  Future<void> _refresh() async {
    try {
      final assets = await ApiService.instance.fetchAssets();
      final returns = await ApiService.instance.fetchReturns();

      for (var asset in assets) {
        final returned = returns.any((r) => r['IssueId'] == asset.issueId);
        if (returned) {
          asset.status = "Available";
          asset.issueId = null;
          asset.lastIssue = null;
        }
      }

      setState(() {
        _allAssets = assets;
        _filteredAssets = assets; // initialize with all assets
        _futureAssets = Future.value(assets);
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error fetching assets: $e')));
    }
  }

  Future<void> _issueAsset(Asset asset) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => IssueDialog(assetId: asset.assetId),
    );

    if (result != null && result['IssueId'] != null) {
      final issueId = result['IssueId'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Asset issued successfully (Issue ID: $issueId)'),
        ),
      );

      setState(() {
        asset.issueId = issueId;
        asset.status = "Issued";
        asset.lastIssue = result;
      });
    }
  }

  Future<void> _returnAsset(int issueId, Asset asset) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => ReturnDialog(issueId: issueId),
    );

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Asset returned successfully')),
      );

      setState(() {
        asset.issueId = null;
        asset.status = "Available";
        asset.lastIssue = null;
      });
    }
  }

  // Filtering function
  void _filterAssets(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredAssets = _allAssets.where((asset) {
        final name = asset.assetName.toLowerCase();
        final category = (asset.category ?? '').toLowerCase();
        final status = (asset.status ?? '').toLowerCase();
        return name.contains(lowerQuery) ||
            category.contains(lowerQuery) ||
            status.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.pushNamed(context, '/add_asset');
          if (added == true) {
            _refresh();
          }
        },
        child: const Icon(Icons.add, color: Color.fromARGB(255, 171, 186, 172)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Column(
          children: [
            // 🔍 Search bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                onChanged: _filterAssets,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color.fromARGB(255, 183, 73, 73),
                  ),
                  hintText: 'Search assets...',
                  hintStyle: const TextStyle(
                    color: Color.fromARGB(255, 3, 0, 18),
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(255, 240, 246, 247),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ),

            // 🧾 Asset list
            Expanded(
              child: FutureBuilder<List<Asset>>(
                future: _futureAssets,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (_filteredAssets.isEmpty) {
                    return const Center(child: Text('No assets found'));
                  }

                  return ListView.builder(
                    itemCount: _filteredAssets.length,
                    itemBuilder: (context, index) {
                      final asset = _filteredAssets[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 1,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Name row
                              Row(
                                children: [
                                  const Expanded(
                                    flex: 2,
                                    child: Text(
                                      'NAME:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors
                                            .grey[200], // background color of the box
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.grey,
                                        ), // border color
                                      ),
                                      child: Text(asset.assetName),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              // Category row
                              Row(
                                children: [
                                  const Expanded(
                                    flex: 2,
                                    child: Text(
                                      'CATEGORY:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors
                                            .grey[200], // background color of the box
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.grey,
                                        ), // border color
                                      ),
                                      child: Text(asset.category ?? '-'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              // Status row
                              Row(
                                children: [
                                  const Expanded(
                                    flex: 2,
                                    child: Text(
                                      'STATUS:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors
                                            .grey[200], // background color of the box
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.grey,
                                        ), // border color
                                      ),
                                      child: Text(asset.status ?? '-'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              // View image link
                              asset.photoUrl != null
                                  ? GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/view_image',
                                          arguments: asset.photoUrl,
                                        );
                                      },
                                      child: const Text(
                                        'View Image',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    )
                                  : const Text('No image available'),
                              const SizedBox(height: 8),
                              // Buttons
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: asset.issueId == null
                                        ? () => _issueAsset(asset)
                                        : () {
                                            if (asset.lastIssue != null) {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    IssueDetailsDialog(
                                                      issue: asset.lastIssue!,
                                                    ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Issue details not available',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                    child: Text(
                                      asset.issueId == null
                                          ? 'Issue'
                                          : 'View Issue Details',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: asset.issueId != null
                                        ? () => _returnAsset(
                                            asset.issueId!,
                                            asset,
                                          )
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text('Return'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
