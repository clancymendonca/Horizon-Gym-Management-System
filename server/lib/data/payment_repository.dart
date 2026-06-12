import "package:postgres/postgres.dart";

import "../config/database.dart";

class PaymentRepository {
  /// Records a payment. Pass [session] to run inside an enclosing
  /// transaction (e.g. together with a membership renewal).
  Future<Map<String, dynamic>> create({
    required int memberId,
    required String amount,
    required String method,
    String? invoiceRef,
    String? notes,
    int? createdBy,
    Session? session,
  }) async {
    final conn = session ?? await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        INSERT INTO payment_records (member_id, amount, method, invoice_ref, notes, created_by)
        VALUES (@memberId, @amount, @method, @invoiceRef, @notes, @createdBy)
        RETURNING id, member_id AS "memberId", amount, paid_at AS "paidAt", method, invoice_ref AS "invoiceRef", notes
      """),
      parameters: {
        "memberId": memberId,
        "amount": amount,
        "method": method,
        "invoiceRef": invoiceRef,
        "notes": notes,
        "createdBy": createdBy,
      },
    );
    return result.first.toColumnMap();
  }

  Future<List<Map<String, dynamic>>> listByMember(int memberId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT id, member_id AS "memberId", amount, paid_at AS "paidAt", method, invoice_ref AS "invoiceRef", notes
        FROM payment_records
        WHERE member_id = @memberId
        ORDER BY paid_at DESC
      """),
      parameters: {"memberId": memberId},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<List<Map<String, dynamic>>> monthlyRevenue({
    required DateTime from,
    required DateTime to,
  }) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          to_char(date_trunc('month', paid_at), 'YYYY-MM') AS month,
          COALESCE(SUM(amount), 0)::numeric(12,2) AS total,
          COUNT(*)::int AS count
        FROM payment_records
        WHERE paid_at >= @from AND paid_at < @to
        GROUP BY 1
        ORDER BY 1 ASC
      """),
      parameters: {"from": from, "to": to},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<Map<String, dynamic>> summary() async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          COALESCE(SUM(amount), 0)::numeric(10,2) AS total_collected,
          COUNT(*)::int AS payments_count
        FROM payment_records
      """),
    );
    return result.first.toColumnMap();
  }
}
