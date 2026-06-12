import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";
import "../core/request_body.dart";
import "../data/member_repository.dart";
import "../data/notification_repository.dart";
import "../middleware/require_auth.dart";
import "../services/email_service.dart";

Router retentionRoutes({EmailService? emailService}) {
  final router = Router();
  final members = MemberRepository();
  final notifications = NotificationRepository();
  final email = emailService ?? EmailService();

  router.get("/retention/cohorts", (Request request) async {
    final days = int.tryParse(request.requestedUri.queryParameters["days"] ?? "7") ?? 7;
    // package_expiry is a DATE; compare against date-only "today" so members
    // expiring today count as expiring soon, not already expired.
    final today = _dateOnly(DateTime.now());
    final cutoff = today.add(Duration(days: days));
    final expiringSoon = await members.listExpiringBetween(today, cutoff);
    final expired = await members.listExpired(today);
    return jsonResponse({
      "success": true,
      "expiringSoon": expiringSoon,
      "expired": expired,
    });
  });

  /// Sends (or logs, when SMTP is not configured / member has no email)
  /// a reminder for one member and records it in notification history.
  Future<Map<String, dynamic>> sendReminder({
    required Map<String, dynamic> member,
    required String title,
    required String body,
    int? sentBy,
  }) async {
    final memberId = (member["memberId"] as num?)?.toInt();
    final recipient = member["memberEmail"]?.toString().trim() ?? "";

    var status = "logged";
    if (recipient.isEmpty) {
      status = "skipped: member has no email";
    } else if (!email.isConfigured) {
      status = "logged: SMTP not configured";
    } else {
      try {
        await email.send(to: recipient, subject: title, body: body);
        status = "sent";
      } catch (error) {
        status = "failed: $error";
      }
    }

    return notifications.create(
      memberId: memberId,
      type: "renewal",
      title: title,
      body: body,
      sentBy: sentBy,
      deliveryStatus: status,
      recipient: recipient.isEmpty ? null : recipient,
    );
  }

  router.post("/retention/reminders", (Request request) async {
    final auth = authFromRequest(request);
    final body = await parseJsonBody(request);
    final memberId = int.tryParse(body["memberId"]?.toString() ?? "");
    final title = body["title"]?.toString().trim() ?? "";
    final message = body["body"]?.toString().trim() ?? "";
    if (memberId == null) {
      return jsonResponse({"success": false, "error": "memberId is required"}, statusCode: 400);
    }

    final member = await members.getMemberById(memberId);
    if (member == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }

    final saved = await sendReminder(
      member: member,
      title: title.isEmpty ? "Membership Reminder" : title,
      body: message.isEmpty ? "Your membership is due for renewal." : message,
      sentBy: auth?.userId,
    );
    return jsonResponse({"success": true, "data": saved}, statusCode: 201);
  });

  router.post("/retention/reminders/bulk", (Request request) async {
    final auth = authFromRequest(request);
    final body = await parseJsonBody(request);
    final days = int.tryParse(body["days"]?.toString() ?? "7") ?? 7;
    final target = body["target"]?.toString().trim() ?? "both";
    if (!{"expiringSoon", "expired", "both"}.contains(target)) {
      return jsonResponse(
        {"success": false, "error": "target must be expiringSoon, expired or both"},
        statusCode: 400,
      );
    }
    final title = body["title"]?.toString().trim() ?? "";
    final message = body["body"]?.toString().trim() ?? "";

    final today = _dateOnly(DateTime.now());
    final recipients = <Map<String, dynamic>>[
      if (target == "expiringSoon" || target == "both")
        ...await members.listExpiringBetween(today, today.add(Duration(days: days))),
      if (target == "expired" || target == "both") ...await members.listExpired(today),
    ];

    var sent = 0;
    var failed = 0;
    var skipped = 0;
    final results = <Map<String, dynamic>>[];
    for (final member in recipients) {
      final saved = await sendReminder(
        member: member,
        title: title.isEmpty ? "Membership Reminder" : title,
        body: message.isEmpty
            ? "Hi ${member["memberName"]}, your Horizon Gym membership "
                "expires on ${member["packageExpiry"]}. Please renew soon."
            : message,
        sentBy: auth?.userId,
      );
      final status = saved["deliveryStatus"]?.toString() ?? "";
      if (status == "sent") {
        sent++;
      } else if (status.startsWith("failed")) {
        failed++;
      } else {
        skipped++;
      }
      results.add(saved);
    }

    return jsonResponse({
      "success": true,
      "summary": {
        "total": recipients.length,
        "sent": sent,
        "failed": failed,
        "loggedOrSkipped": skipped,
      },
      "data": results,
    }, statusCode: 201);
  });

  router.get("/retention/reminders/history", (Request request) async {
    final limit = (int.tryParse(request.requestedUri.queryParameters["limit"] ?? "50") ?? 50)
        .clamp(1, 200);
    final offset = (int.tryParse(request.requestedUri.queryParameters["offset"] ?? "0") ?? 0)
        .clamp(0, 1 << 31);
    final data = await notifications.list(limit: limit, offset: offset);
    return jsonResponse({"success": true, "data": data});
  });

  return router;
}

DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);
