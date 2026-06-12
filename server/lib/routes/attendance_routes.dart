import "package:postgres/postgres.dart";
import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";
import "../core/request_body.dart";
import "../data/attendance_repository.dart";
import "../data/member_repository.dart";
import "../middleware/require_auth.dart";

Router attendanceRoutes() {
  final router = Router();
  final repo = AttendanceRepository();
  final members = MemberRepository();

  router.get("/attendance/daily", (Request request) async {
    final dateRaw = request.requestedUri.queryParameters["date"];
    final day = DateTime.tryParse(dateRaw ?? "") ?? DateTime.now();
    final data = await repo.listDaily(day);
    return jsonResponse({"success": true, "data": data});
  });

  router.get("/attendance/member/<memberId>", (Request request, String memberId) async {
    final id = int.tryParse(memberId);
    if (id == null) {
      return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
    }
    final data = await repo.memberHistory(id);
    return jsonResponse({"success": true, "data": data});
  });

  router.post("/attendance/check-in", (Request request) async {
    final auth = authFromRequest(request);
    final body = await parseJsonBody(request);
    final memberId = int.tryParse(body["memberId"]?.toString() ?? "");
    if (memberId == null) {
      return jsonResponse({"success": false, "error": "memberId is required"}, statusCode: 400);
    }
    final member = await members.getMemberById(memberId);
    if (member == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }
    final open = await repo.findOpenForMember(memberId);
    if (open != null) {
      return jsonResponse(
        {
          "success": false,
          "error": "Member already has an open check-in",
          "data": open,
        },
        statusCode: 409,
      );
    }
    try {
      final data = await repo.checkIn(
        memberId: memberId,
        createdBy: auth?.userId,
        notes: body["notes"]?.toString(),
      );
      return jsonResponse({"success": true, "data": data}, statusCode: 201);
    } on ServerException catch (e) {
      // Unique partial index on open check-ins: a concurrent request won.
      if (e.code == "23505") {
        return jsonResponse(
          {"success": false, "error": "Member already has an open check-in"},
          statusCode: 409,
        );
      }
      rethrow;
    }
  });

  router.post("/attendance/check-out", (Request request) async {
    final body = await parseJsonBody(request);
    final attendanceId = int.tryParse(body["attendanceId"]?.toString() ?? "");
    if (attendanceId == null) {
      return jsonResponse(
        {"success": false, "error": "attendanceId is required"},
        statusCode: 400,
      );
    }
    final data = await repo.checkOut(attendanceId);
    if (data == null) {
      return jsonResponse(
        {"success": false, "error": "Attendance record not found or already checked out"},
        statusCode: 404,
      );
    }
    return jsonResponse({"success": true, "data": data});
  });

  return router;
}
