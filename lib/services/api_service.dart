import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart';
import 'package:my_app/models/asset.dart';

class ApiService {
  // Private constructor for singleton
  ApiService._privateConstructor() : _dio = Dio() {
    _dio.interceptors.add(
      LogInterceptor(responseBody: true, requestBody: true),
    );
  }

  // Singleton instance
  static final ApiService instance = ApiService._privateConstructor();

  late final Dio _dio;
  String? _baseUrl;

  //get _dio => null;

  /// Initialize service (must be called after app starts)
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString('baseUrl') ?? "http://default-url.com";
    _dio.options = BaseOptions(
      baseUrl: _baseUrl!,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );
  }

  /// Save base URL in SharedPreferences
  Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('baseUrl', url);
    _baseUrl = url;
    _dio.options.baseUrl = url;
  }

  /// Get saved base URL
  Future<String?> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('baseUrl');
  }

  /// Get stored token from SharedPreferences
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  /// Upload asset file
  Future<Response> uploadAsset(String filePath) async {
    final fileName = basename(filePath);
    final formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final token = await getToken();
    return _dio.post(
      "/upload",
      data: formData,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  /// Login API
  Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      final response = await _dio.post(
        "/api/users/login",
        data: {"UserName": username, "PasswordHash": password},
      );

      if (response.statusCode == 200) {
        return response.data; // {UserId, UserName, FullName, UserType}
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch assets and merge with latest issue
  Future<List<Asset>> fetchAssets() async {
    final token = await getToken();

    // 1. Fetch assets
    final assetsResponse = await _dio.get(
      "/api/assets/list",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    final List assetData = assetsResponse.data as List;
    final assets = assetData.map((json) => Asset.fromJson(json)).toList();

    // 2. Fetch issues
    final issuesResponse = await _dio.get(
      "/api/issues/list",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    final List issueData = issuesResponse.data as List;

    // 3. Keep only latest issue for each AssetId
    final Map<int, Map<String, dynamic>> latestIssueMap = {};
    for (var issue in issueData) {
      final int assetId = issue['AssetId'];
      final String? dateStr = issue['IssueDate'];
      DateTime issueDate;

      try {
        issueDate = DateTime.parse(dateStr ?? '');
      } catch (_) {
        issueDate = DateTime.fromMillisecondsSinceEpoch(0);
      }

      if (!latestIssueMap.containsKey(assetId)) {
        latestIssueMap[assetId] = issue;
      } else {
        final existing = latestIssueMap[assetId]!;
        final existingDate =
            DateTime.tryParse(existing['IssueDate'] ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);

        if (issueDate.isAfter(existingDate)) {
          latestIssueMap[assetId] = issue;
        }
      }
    }

    // 4. Merge latest issue info into assets
    for (var asset in assets) {
      if (latestIssueMap.containsKey(asset.assetId)) {
        final issue = latestIssueMap[asset.assetId]!;
        asset.issueId = issue['IssueId'];
        asset.status = "Issued";
        asset.lastIssue = issue;
      } else {
        asset.issueId = null;
        asset.status = "Available";
        asset.lastIssue = null;
      }
    }

    return assets;
  }

  /// Issue asset
  Future<Map<String, dynamic>> issueAsset({
    required int assetId,
    required String beneficiaryName,
    required String address,
    required String mobileNo,
    required String clientName,
    required String referencedBy,
    required int issuedBy,
    String? remarks,
  }) async {
    final response = await _dio.post(
      "/api/issues/add",
      data: {
        "AssetId": assetId,
        "BeneficiaryName": beneficiaryName,
        "Address": address,
        "MobileNo": mobileNo,
        "ClientName": clientName,
        "ReferencedBy": referencedBy,
        "IssuedBy": issuedBy,
        "Remarks": remarks,
      },
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception("Failed to issue asset");
    }
  }

  /// Return asset
  Future<Map<String, dynamic>> returnAsset({
    required int issueId,
    required String returnedBy,
    required String mobileNo,
    required int receivedBy,
    String? remarks,
  }) async {
    final response = await _dio.post(
      "/Returns/Add",
      data: {
        "IssueId": issueId,
        "ReturnedBy": returnedBy,
        "MobileNo": mobileNo,
        "ReceivedBy": receivedBy,
        "Remarks": remarks,
      },
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception("Failed to return asset");
    }
  }

  /// Upload asset file along with additional data
  Future<Map<String, dynamic>> uploadAssetWithData({
    required String filePath,
    required Map<String, dynamic> data,
  }) async {
    final fileName = basename(filePath);
    final formData = FormData.fromMap({
      ...data, // Spread the extra data fields
      "file": await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final token = await getToken();

    final response = await _dio.post(
      "/api/assets/add", // Adjust endpoint if needed
      data: formData,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to upload asset');
    }
  }

  // In ApiService
  Future<List<Map<String, dynamic>>> fetchReturns() async {
    final token = await getToken();
    final response = await _dio.get(
      "/Returns/List",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    final List data = response.data as List;
    return data.cast<Map<String, dynamic>>();
  }

  /// Register user
  Future<Response> registerUser({
    required String username,
    required String password,
    required String fullname,
    String? mobile,
    String? designation,
    String? usertype,
  }) async {
    final response = await _dio.post(
      "/api/users/register",
      data: {
        "UserName": username,
        "PasswordHash": password,
        "FullName": fullname,
        "MobileNo": mobile,
        "Designation": designation,
        "UserType": usertype,
      },
    );
    return response;
  }
}
