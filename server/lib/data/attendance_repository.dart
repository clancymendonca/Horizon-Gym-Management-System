import "package:postgres/postgres.dart";

import "../config/database.dart";

class AttendanceRepository {
  Future<Map<String, dynamic>?> findOpenForMember(int memberId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT id, member_id AS "memberId", check_in_at AS "checkInAt", check_out_at AS "checkOutAt", notes
        FROM attendance_records
        WHERE member_id = @memberId AND check_out_at IS NULL
        ORDER BY check_in_at DESC
        LIMIT 1
      """),
      parameters: {"memberId": memberId},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>> checkIn({
    required int memberId,
    int? createdBy,
    String? notes,
  }) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        INSERT INTO attendance_records (member_id, created_by, notes)
        VALUES (@memberId, @createdBy, @notes)
        RETURNING id, member_id AS "memberId", check_in_at AS "checkInAt", check_out_at AS "checkOutAt", notes
      """),
      parameters: {"memberId": memberId, "createdBy": createdBy, "notes": notes},
    );
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>?> checkOut(int attendanceId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        UPDATE attendance_records
        SET check_out_at = NOW()
        WHERE id = @attendanceId AND check_out_at IS NULL
        RETURNING id, member_id AS "memberId", check_in_at AS "checkInAt", check_out_at AS "checkOutAt", notes
      """),
      parameters: {"attendanceId": attendanceId},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<List<Map<String, dynamic>>> listDaily(DateTime day) async {
    final conn = await Database.connection();
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    final result = await conn.execute(
      Sql.named("""
        SELECT
          a.id,
          a.member_id AS "memberId",
          m.member_name AS "memberName",
          a.check_in_at AS "checkInAt",
          a.check_out_at AS "checkOutAt",
          a.notes
        FROM attendance_records a
        JOIN member_details m ON m.member_id = a.member_id
        WHERE a.check_in_at >= @start AND a.check_in_at < @end
        ORDER BY a.check_in_at DESC
      """),
      parameters: {"start": start, "end": end},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<List<Map<String, dynamic>>> memberHistory(int memberId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT id, member_id AS "memberId", check_in_at AS "checkInAt", check_out_at AS "checkOutAt", notes
        FROM attendance_records
        WHERE member_id = @memberId
        ORDER BY check_in_at DESC
      """),
      parameters: {"memberId": memberId},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }
}
