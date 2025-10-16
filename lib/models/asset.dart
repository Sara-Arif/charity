class Asset {
  final int assetId;
  final String assetName;
  final String? category;
  final String? photoUrl;
  String? status; // <-- made mutable
  int? issueId; // <-- made mutable
  Map<String, dynamic>? lastIssue; // 👈 added

  Asset({
    required this.assetId,
    required this.assetName,
    this.category,
    this.photoUrl,
    this.status,
    this.issueId,
    this.lastIssue,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      assetId: json['AssetId'],
      assetName: json['AssetName'] ?? '',
      category: json['Category'],
      photoUrl: json['PhotoUrl'],
      status: json['Status'],
      issueId: json['IssueId'],
    );
  }
}
