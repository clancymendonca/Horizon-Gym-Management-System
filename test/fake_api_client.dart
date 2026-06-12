import "package:horizon_gym_flutter/models/gym_package.dart";
import "package:horizon_gym_flutter/models/member.dart";
import "package:horizon_gym_flutter/services/api_client.dart";

/// In-memory ApiClient double for widget tests. No HTTP calls are made.
class FakeApiClient extends ApiClient {
  FakeApiClient({
    this.loginResult = true,
    this.role = "admin",
    List<Member>? members,
    List<GymPackage>? packages,
  })  : members = members ??
            const [
              Member(
                memberId: 1,
                memberName: "Alice Strong",
                membershipPackage: "GENERAL MEMBERSHIP - 1 MONTH",
                packageExpiry: "2099-01-01",
              ),
              Member(
                memberId: 2,
                memberName: "Bob Lifting",
                membershipPackage: "PERSONAL TRAINING - 1 MONTH",
                packageExpiry: "2000-01-01",
              ),
            ],
        packages = packages ??
            const [
              GymPackage(
                packageId: 1,
                packageName: "GENERAL MEMBERSHIP - 1 MONTH",
                packageDuration: "1 MONTH",
                packagePrice: "1200.00",
              ),
            ];

  final bool loginResult;
  final String role;
  final List<Member> members;
  final List<GymPackage> packages;
  int loginCalls = 0;

  @override
  Future<bool> login({required String username, required String password}) async {
    loginCalls++;
    if (!loginResult) {
      throw ApiException("Invalid username or password", statusCode: 401);
    }
    return true;
  }

  @override
  Future<bool> verifySession() async => true;

  @override
  Future<bool> hasStoredSession() async => false;

  @override
  Future<String?> getCurrentRole() async => role;

  @override
  Future<void> logout() async {}

  @override
  Future<int> getMembersCount({String? q}) async => members.length;

  @override
  Future<List<Member>> getMembers({int limit = 500, int offset = 0}) async => members;

  @override
  Future<PagedMembersResponse> getMembersPaged({
    int limit = 50,
    int offset = 0,
    String? q,
  }) async {
    final query = q?.trim().toLowerCase() ?? "";
    final filtered = members
        .where((m) => query.isEmpty || m.memberName.toLowerCase().contains(query))
        .toList();
    return PagedMembersResponse(
      members: filtered,
      limit: limit,
      offset: offset,
      count: filtered.length,
      total: filtered.length,
    );
  }

  @override
  Future<List<GymPackage>> getPackages() async => packages;

  @override
  Future<Map<String, dynamic>> getReportDashboard() async => {
        "memberCount": members.length,
        "payments": {"total_collected": "1200.00", "payments_count": 1},
        "todayAttendanceCount": 0,
      };

  @override
  Future<List<Map<String, dynamic>>> getAttendanceDaily({DateTime? date}) async => const [];

  @override
  Future<List<Map<String, dynamic>>> getReminderHistory({
    int limit = 50,
    int offset = 0,
  }) async =>
      const [];

  @override
  Future<List<Map<String, dynamic>>> getRevenueReport() async => const [];

  @override
  Future<List<Map<String, dynamic>>> getPackageDistribution() async => const [];

  @override
  Future<Map<String, dynamic>> getRetentionCohorts({int days = 7}) async => const {
        "expiringSoon": [],
        "expired": [],
      };
}
