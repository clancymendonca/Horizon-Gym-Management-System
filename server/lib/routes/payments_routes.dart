import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";
import "../core/request_body.dart";
import "../data/member_repository.dart";
import "../data/payment_repository.dart";
import "../middleware/require_auth.dart";

Router paymentsRoutes() {
  final router = Router();
  final repo = PaymentRepository();
  final members = MemberRepository();

  router.post("/payments", (Request request) async {
    final auth = authFromRequest(request);
    final body = await parseJsonBody(request);
    final memberId = int.tryParse(body["memberId"]?.toString() ?? "");
    final amount = body["amount"]?.toString().trim() ?? "";
    final method = body["method"]?.toString().trim() ?? "cash";
    if (memberId == null || amount.isEmpty) {
      return jsonResponse(
        {"success": false, "error": "memberId and amount are required"},
        statusCode: 400,
      );
    }
    final amountValue = num.tryParse(amount);
    if (amountValue == null || amountValue <= 0) {
      return jsonResponse(
        {"success": false, "error": "amount must be a positive number"},
        statusCode: 400,
      );
    }
    final member = await members.getMemberById(memberId);
    if (member == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }
    final data = await repo.create(
      memberId: memberId,
      amount: amount,
      method: method,
      invoiceRef: body["invoiceRef"]?.toString(),
      notes: body["notes"]?.toString(),
      createdBy: auth?.userId,
    );
    return jsonResponse({"success": true, "data": data}, statusCode: 201);
  });

  router.get("/payments/member/<memberId>", (Request request, String memberId) async {
    final id = int.tryParse(memberId);
    if (id == null) {
      return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
    }
    final data = await repo.listByMember(id);
    return jsonResponse({"success": true, "data": data});
  });

  router.get("/payments/summary", (Request request) async {
    final data = await repo.summary();
    return jsonResponse({"success": true, "data": data});
  });

  return router;
}
