import "dart:convert";

import "package:http/http.dart" as http;

import "../config.dart";
import "../models/gym_package.dart";
import "../models/member.dart";
import "session_store.dart";

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class CreateMemberPayload {
  final String memberName;
  final String joinDate;
  final String membershipPackage;
  final String? memberPhone;
  final String? memberEmail;
  final String? memberAddress;
  final String? memberGender;
  final String? dateOfBirth;
  final String? memberImage;

  const CreateMemberPayload({
    required this.memberName,
    required this.joinDate,
    required this.membershipPackage,
    this.memberPhone,
    this.memberEmail,
    this.memberAddress,
    this.memberGender,
    this.dateOfBirth,
    this.memberImage,
  });

  Map<String, dynamic> toJson() {
    return {
      "memberName": memberName,
      "joinDate": joinDate,
      "membershipPackage": membershipPackage,
      "memberPhone": memberPhone,
      "memberEmail": memberEmail,
      "memberAddress": memberAddress,
      "memberGender": memberGender,
      "dateOfBirth": dateOfBirth,
      "memberImage": memberImage,
    };
  }
}

class PagedMembersResponse {
  const PagedMembersResponse({
    required this.members,
    required this.limit,
    required this.offset,
    required this.count,
    required this.total,
  });

  final List<Member> members;
  final int limit;
  final int offset;

  /// Number of items in this page.
  final int count;

  /// Total matching rows on the server (respects the search filter).
  final int total;
}

class ApiClient {
  ApiClient({SessionStore? sessionStore})
      : _sessionStore = sessionStore ?? SessionStore();

  final SessionStore _sessionStore;

  /// In-flight token refresh, shared so concurrent 401s refresh only once.
  Future<bool>? _refreshing;

  Uri _uri(String path) => Uri.parse("${AppConfig.baseUrl}$path");

  Future<Map<String, String>> _headers() async {
    final token = await _sessionStore.readToken();
    final headers = <String, String>{"Content-Type": "application/json"};
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  /// Sends an authorized request. On 401 the session is refreshed once and
  /// the request retried, so an access token expiring mid-session does not
  /// break user actions.
  Future<http.Response> _send(
    String method,
    Uri uri, {
    Object? jsonBody,
  }) async {
    final response = await _rawSend(method, uri, jsonBody: jsonBody);
    if (response.statusCode != 401) return response;
    final refreshed = await _refreshOnce();
    if (!refreshed) return response;
    return _rawSend(method, uri, jsonBody: jsonBody);
  }

  Future<http.Response> _rawSend(
    String method,
    Uri uri, {
    Object? jsonBody,
  }) async {
    final headers = await _headers();
    final body = jsonBody == null ? null : jsonEncode(jsonBody);
    switch (method) {
      case "GET":
        return http.get(uri, headers: headers);
      case "POST":
        return http.post(uri, headers: headers, body: body);
      case "PUT":
        return http.put(uri, headers: headers, body: body);
      case "PATCH":
        return http.patch(uri, headers: headers, body: body);
      case "DELETE":
        return http.delete(uri, headers: headers);
      default:
        throw ArgumentError("Unsupported HTTP method: $method");
    }
  }

  Future<bool> _refreshOnce() {
    return _refreshing ??=
        refreshSession().whenComplete(() => _refreshing = null);
  }

  /// Decodes a JSON object body, converting malformed payloads (HTML proxy
  /// errors, truncated responses) into a readable [ApiException].
  Map<String, dynamic> _decodeMap(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    throw ApiException(
      "Unexpected server response (${response.statusCode})",
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _dataMap(http.Response response) {
    final data = _decodeMap(response)["data"];
    if (data is Map<String, dynamic>) return data;
    throw ApiException(
      "Unexpected server response shape",
      statusCode: response.statusCode,
    );
  }

  List<Map<String, dynamic>> _dataList(http.Response response) {
    final data = _decodeMap(response)["data"];
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  ApiException _exceptionFromResponse(http.Response response, String fallback) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final error = body["error"]?.toString();
      if (error != null && error.isNotEmpty) {
        return ApiException(error, statusCode: response.statusCode);
      }
    } catch (_) {}
    return ApiException(fallback, statusCode: response.statusCode);
  }

  /// Logs in and stores tokens. Throws [ApiException] with the server's
  /// error message (e.g. "Invalid username or password") on failure.
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      _uri("/api/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = _decodeMap(response);
      if (body["success"] == true) {
        final token = body["token"]?.toString();
        final refreshToken = body["refreshToken"]?.toString();
        if (token != null && token.isNotEmpty) {
          await _sessionStore.saveToken(token);
        }
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await _sessionStore.saveRefreshToken(refreshToken);
        }
        return true;
      }
    }
    throw _exceptionFromResponse(
      response,
      "Login failed (${response.statusCode})",
    );
  }

  Future<bool> verifySession() async {
    final response = await _send("GET", _uri("/api/auth/verify"));
    if (response.statusCode != 200) return false;
    try {
      final body = _decodeMap(response);
      final role = (body["user"] as Map<String, dynamic>?)?["role"]?.toString();
      if (role != null && role.isNotEmpty) await _sessionStore.saveRole(role);
      return body["valid"] == true;
    } on ApiException {
      return false;
    }
  }

  Future<String?> getCurrentRole() => _sessionStore.readRole();

  Future<bool> refreshSession() async {
    final refreshToken = await _sessionStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    final response = await http.post(
      _uri("/api/auth/refresh"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"refreshToken": refreshToken}),
    );
    if (response.statusCode != 200) return false;
    final Map<String, dynamic> body;
    try {
      body = _decodeMap(response);
    } on ApiException {
      return false;
    }
    final token = body["token"]?.toString();
    final newRefresh = body["refreshToken"]?.toString();
    if (token == null || token.isEmpty || newRefresh == null || newRefresh.isEmpty) {
      return false;
    }
    await _sessionStore.saveToken(token);
    await _sessionStore.saveRefreshToken(newRefresh);
    return true;
  }

  Future<void> logout() async {
    final token = await _sessionStore.readToken();
    if (token != null && token.isNotEmpty) {
      final refreshToken = await _sessionStore.readRefreshToken();
      try {
        await http.post(
          _uri("/api/auth/logout"),
          headers: await _headers(),
          body: jsonEncode({"refreshToken": refreshToken ?? ""}),
        );
      } catch (_) {
        // Clear the local session even if the server is unreachable.
      }
    }
    await _sessionStore.clearToken();
  }

  Future<bool> hasStoredSession() async {
    final token = await _sessionStore.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<int> getMembersCount({String? q}) async {
    final query = <String, String>{
      if (q != null && q.trim().isNotEmpty) "q": q.trim(),
    };
    final response = await _send(
      "GET",
      _uri("/api/members/count").replace(queryParameters: query),
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to load member count (${response.statusCode})",
      );
    }
    return (_decodeMap(response)["count"] as num?)?.toInt() ?? 0;
  }

  Future<PagedMembersResponse> getMembersPaged({
    int limit = 50,
    int offset = 0,
    String? q,
  }) async {
    final query = <String, String>{
      "limit": "$limit",
      "offset": "$offset",
      if (q != null && q.trim().isNotEmpty) "q": q.trim(),
    };
    final response = await _send(
      "GET",
      _uri("/api/members").replace(queryParameters: query),
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to load members (${response.statusCode})",
      );
    }
    final body = _decodeMap(response);
    final data = (body["data"] as List<dynamic>? ?? const []);
    final pagination = body["pagination"] as Map<String, dynamic>? ?? const {};
    final count = (pagination["count"] as num?)?.toInt() ?? data.length;
    return PagedMembersResponse(
      members: data
          .whereType<Map<String, dynamic>>()
          .map(Member.fromJson)
          .toList(),
      limit: (pagination["limit"] as num?)?.toInt() ?? limit,
      offset: (pagination["offset"] as num?)?.toInt() ?? offset,
      count: count,
      total: (pagination["total"] as num?)?.toInt() ?? count,
    );
  }

  Future<List<Member>> getMembers({int limit = 500, int offset = 0}) async {
    final paged = await getMembersPaged(limit: limit, offset: offset);
    return paged.members;
  }

  Future<Member> getMemberById(int memberId) async {
    final response = await _send("GET", _uri("/api/members/$memberId"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to load member details (${response.statusCode})",
      );
    }
    return Member.fromJson(_dataMap(response));
  }

  Future<Member> createMember(CreateMemberPayload payload) async {
    final response = await _send(
      "POST",
      _uri("/api/members"),
      jsonBody: payload.toJson(),
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(
        response,
        "Failed to create member (${response.statusCode})",
      );
    }
    return Member.fromJson(_dataMap(response));
  }

  Future<void> renewMember({
    required int memberId,
    required String memberName,
    required String membershipPackage,
    required String renewalDate,
    String? paymentAmount,
    String? paymentMethod,
  }) async {
    final response = await _send(
      "PUT",
      _uri("/api/members/$memberId"),
      jsonBody: {
        "memberName": memberName,
        "membershipPackage": membershipPackage,
        "renewaldate": renewalDate,
        if (paymentAmount != null && paymentAmount.trim().isNotEmpty)
          "payment": {
            "amount": paymentAmount.trim(),
            "method": paymentMethod ?? "cash",
          },
      },
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to renew member (${response.statusCode})",
      );
    }
  }

  Future<Member> updateMember({
    required int memberId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await _send(
      "PATCH",
      _uri("/api/members/$memberId"),
      jsonBody: updates,
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to update member (${response.statusCode})",
      );
    }
    return Member.fromJson(_dataMap(response));
  }

  Future<void> deleteMember(int memberId) async {
    final response = await _send("DELETE", _uri("/api/members/$memberId"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to delete member (${response.statusCode})",
      );
    }
  }

  Future<List<GymPackage>> getPackages() async {
    final response = await _send("GET", _uri("/api/packages"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to load packages (${response.statusCode})",
      );
    }
    return _dataList(response).map(GymPackage.fromJson).toList();
  }

  Future<void> createPackage({
    required String packageName,
    required String packagePrice,
    required String packageDuration,
  }) async {
    final response = await _send(
      "POST",
      _uri("/api/packages"),
      jsonBody: {
        "packageName": packageName,
        "packagePrice": packagePrice,
        "packageDuration": packageDuration,
      },
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(
        response,
        "Failed to create package (${response.statusCode})",
      );
    }
  }

  Future<void> deletePackage(int packageId) async {
    final response = await _send("DELETE", _uri("/api/packages/$packageId"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to delete package (${response.statusCode})",
      );
    }
  }

  Future<void> updatePackage({
    required int packageId,
    required String packageName,
    required String packagePrice,
    required String packageDuration,
  }) async {
    final response = await _send(
      "PUT",
      _uri("/api/packages/$packageId"),
      jsonBody: {
        "packageName": packageName,
        "packagePrice": packagePrice,
        "packageDuration": packageDuration,
      },
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(
        response,
        "Failed to update package (${response.statusCode})",
      );
    }
  }

  Future<List<Map<String, dynamic>>> getAttendanceDaily({DateTime? date}) async {
    final query = <String, String>{
      if (date != null)
        "date": "${date.year.toString().padLeft(4, '0')}-"
            "${date.month.toString().padLeft(2, '0')}-"
            "${date.day.toString().padLeft(2, '0')}",
    };
    final response = await _send(
      "GET",
      _uri("/api/attendance/daily").replace(queryParameters: query),
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load attendance");
    }
    return _dataList(response);
  }

  Future<void> attendanceCheckIn(int memberId, {String? notes}) async {
    final response = await _send(
      "POST",
      _uri("/api/attendance/check-in"),
      jsonBody: {"memberId": memberId, "notes": notes},
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(response, "Failed to check-in");
    }
  }

  Future<void> attendanceCheckOut(int attendanceId) async {
    final response = await _send(
      "POST",
      _uri("/api/attendance/check-out"),
      jsonBody: {"attendanceId": attendanceId},
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to check-out");
    }
  }

  Future<Map<String, dynamic>> getRetentionCohorts({int days = 7}) async {
    final response = await _send(
      "GET",
      _uri("/api/retention/cohorts").replace(queryParameters: {"days": "$days"}),
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load cohorts");
    }
    return _decodeMap(response);
  }

  Future<void> logReminder({
    required int memberId,
    required String title,
    required String body,
  }) async {
    final response = await _send(
      "POST",
      _uri("/api/retention/reminders"),
      jsonBody: {"memberId": memberId, "title": title, "body": body},
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(response, "Failed to log reminder");
    }
  }

  /// Sends reminders to a retention cohort. [target] is one of
  /// "expiringSoon", "expired" or "both". Returns the server summary
  /// (total / sent / failed / loggedOrSkipped counts).
  Future<Map<String, dynamic>> sendBulkReminders({
    String target = "both",
    int days = 7,
    String? title,
    String? body,
  }) async {
    final response = await _send(
      "POST",
      _uri("/api/retention/reminders/bulk"),
      jsonBody: {
        "target": target,
        "days": days,
        if (title != null && title.trim().isNotEmpty) "title": title.trim(),
        if (body != null && body.trim().isNotEmpty) "body": body.trim(),
      },
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(response, "Failed to send reminders");
    }
    return _decodeMap(response)["summary"] as Map<String, dynamic>? ?? const {};
  }

  Future<List<Map<String, dynamic>>> getReminderHistory({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _send(
      "GET",
      _uri("/api/retention/reminders/history")
          .replace(queryParameters: {"limit": "$limit", "offset": "$offset"}),
    );
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load reminder history");
    }
    return _dataList(response);
  }

  Future<Map<String, dynamic>> createPayment({
    required int memberId,
    required String amount,
    required String method,
    String? invoiceRef,
    String? notes,
  }) async {
    final response = await _send(
      "POST",
      _uri("/api/payments"),
      jsonBody: {
        "memberId": memberId,
        "amount": amount,
        "method": method,
        "invoiceRef": invoiceRef,
        "notes": notes,
      },
    );
    if (response.statusCode != 201) {
      throw _exceptionFromResponse(response, "Failed to create payment");
    }
    return _dataMap(response);
  }

  Future<List<Map<String, dynamic>>> getPaymentsByMember(int memberId) async {
    final response = await _send("GET", _uri("/api/payments/member/$memberId"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load payments");
    }
    return _dataList(response);
  }

  Future<Map<String, dynamic>> getReportDashboard() async {
    final response = await _send("GET", _uri("/api/reports/dashboard"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load reports");
    }
    return _dataMap(response);
  }

  /// Monthly revenue rows: {month: "YYYY-MM", total, count}.
  Future<List<Map<String, dynamic>>> getRevenueReport() async {
    final response = await _send("GET", _uri("/api/reports/revenue"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load revenue report");
    }
    return _dataList(response);
  }

  /// Member count per package: {package, count}.
  Future<List<Map<String, dynamic>>> getPackageDistribution() async {
    final response = await _send("GET", _uri("/api/reports/package-distribution"));
    if (response.statusCode != 200) {
      throw _exceptionFromResponse(response, "Failed to load package distribution");
    }
    return _dataList(response);
  }
}
