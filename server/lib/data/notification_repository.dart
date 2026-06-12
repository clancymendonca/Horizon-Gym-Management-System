import "package:postgres/postgres.dart";

import "../config/database.dart";

class NotificationRepository {
  Future<Map<String, dynamic>> create({
    int? memberId,
    required String type,
    required String title,
    required String body,
    int? sentBy,
    String deliveryStatus = "logged",
    String? recipient,
  }) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        INSERT INTO notification_history (member_id, notification_type, title, body, sent_by, delivery_status, recipient)
        VALUES (@memberId, @type, @title, @body, @sentBy, @deliveryStatus, @recipient)
        RETURNING
          id,
          member_id AS "memberId",
          notification_type AS "type",
          title,
          body,
          sent_at AS "sentAt",
          delivery_status AS "deliveryStatus",
          recipient
      """),
      parameters: {
        "memberId": memberId,
        "type": type,
        "title": title,
        "body": body,
        "sentBy": sentBy,
        "deliveryStatus": deliveryStatus,
        "recipient": recipient,
      },
    );
    return result.first.toColumnMap();
  }

  Future<List<Map<String, dynamic>>> list({int limit = 50, int offset = 0}) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          n.id,
          n.member_id AS "memberId",
          m.member_name AS "memberName",
          n.notification_type AS "type",
          n.title,
          n.body,
          n.sent_at AS "sentAt",
          n.delivery_status AS "deliveryStatus",
          n.recipient
        FROM notification_history n
        LEFT JOIN member_details m ON m.member_id = n.member_id
        ORDER BY n.sent_at DESC
        LIMIT @limit OFFSET @offset
      """),
      parameters: {"limit": limit, "offset": offset},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }
}
