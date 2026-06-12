import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";
import "../data/attendance_repository.dart";
import "../data/member_repository.dart";
import "../data/payment_repository.dart";

Router reportsRoutes() {
  final router = Router();
  final members = MemberRepository();
  final payments = PaymentRepository();
  final attendance = AttendanceRepository();

  router.get("/reports/dashboard", (Request request) async {
    final memberCount = await members.countMembers();
    final paymentSummary = await payments.summary();
    final todayAttendance = await attendance.listDaily(DateTime.now());
    return jsonResponse({
      "success": true,
      "data": {
        "memberCount": memberCount,
        "payments": paymentSummary,
        "todayAttendanceCount": todayAttendance.length,
      },
    });
  });

  router.get("/reports/revenue", (Request request) async {
    final params = request.requestedUri.queryParameters;
    final now = DateTime.now();
    final defaultFrom = DateTime(now.year, now.month - 5, 1);
    final from = DateTime.tryParse(params["from"] ?? "") ?? defaultFrom;
    final to = DateTime.tryParse(params["to"] ?? "") ?? DateTime(now.year, now.month + 1, 1);
    if (!to.isAfter(from)) {
      return jsonResponse({"success": false, "error": "to must be after from"}, statusCode: 400);
    }
    final data = await payments.monthlyRevenue(from: from, to: to);
    return jsonResponse({
      "success": true,
      "data": data,
      "range": {"from": from.toIso8601String(), "to": to.toIso8601String()},
    });
  });

  router.get("/reports/package-distribution", (Request request) async {
    final data = await members.packageDistribution();
    return jsonResponse({"success": true, "data": data});
  });

  return router;
}
