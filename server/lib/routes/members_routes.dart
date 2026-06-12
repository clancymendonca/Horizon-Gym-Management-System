import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../config/database.dart";
import "../core/json_response.dart";
import "../core/package_expiry.dart";
import "../core/request_body.dart";
import "../data/member_repository.dart";
import "../data/package_repository.dart";
import "../data/payment_repository.dart";
import "../middleware/require_auth.dart";
import "../middleware/require_role.dart";

const _maxPageSize = 200;

Router membersRoutes() {
  final router = Router();
  final members = MemberRepository();
  final packages = PackageRepository();
  final payments = PaymentRepository();
  final ownerOrAdmin = requireRole({"owner", "admin"});

  router.get("/members", (Request request) async {
    final limit = (int.tryParse(request.requestedUri.queryParameters["limit"] ?? "50") ?? 50)
        .clamp(1, _maxPageSize);
    final offset = (int.tryParse(request.requestedUri.queryParameters["offset"] ?? "0") ?? 0)
        .clamp(0, 1 << 31);
    final query = request.requestedUri.queryParameters["q"];
    final data = await members.listMembers(limit: limit, offset: offset, query: query);
    final total = await members.countMembers(query: query);
    return jsonResponse({
      "success": true,
      "data": data,
      "pagination": {
        "limit": limit,
        "offset": offset,
        "count": data.length,
        "total": total,
      },
    });
  });

  router.get("/members/count", (Request request) async {
    final query = request.requestedUri.queryParameters["q"];
    final count = await members.countMembers(query: query);
    return jsonResponse({"success": true, "count": count});
  });

  router.get("/members/<id>", (Request request, String id) async {
    final memberId = int.tryParse(id);
    if (memberId == null) {
      return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
    }
    final data = await members.getMemberById(memberId);
    if (data == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }
    return jsonResponse({"success": true, "data": data});
  });

  router.post("/members", (Request request) async {
    final body = await parseJsonBody(request);
    final memberName = body["memberName"]?.toString().trim() ?? "";
    final joinDateRaw = body["joinDate"]?.toString() ?? "";
    final membershipPackage = body["membershipPackage"]?.toString().trim() ?? "";
    if (memberName.isEmpty || joinDateRaw.isEmpty || membershipPackage.isEmpty) {
      return jsonResponse(
        {"success": false, "error": "memberName, joinDate and membershipPackage are required"},
        statusCode: 400,
      );
    }

    final joinDate = DateTime.tryParse(joinDateRaw);
    if (joinDate == null) {
      return jsonResponse({"success": false, "error": "Invalid joinDate"}, statusCode: 400);
    }

    final packageData = await packages.getPackageByName(membershipPackage);
    if (packageData == null) {
      return jsonResponse({"success": false, "error": "Invalid membership package"}, statusCode: 400);
    }

    final dateOfBirth = DateTime.tryParse(body["dateOfBirth"]?.toString() ?? "");
    final memberAge = calculateAge(dateOfBirth);
    final packageExpiry = calculatePackageExpiry(
      startDate: joinDate,
      packageDuration: packageData["package_duration"]?.toString() ?? "",
    );

    final created = await members.createMember(
      memberName: memberName,
      joinDate: joinDate,
      membershipPackage: membershipPackage,
      memberPhone: body["memberPhone"]?.toString(),
      memberEmail: body["memberEmail"]?.toString(),
      memberAddress: body["memberAddress"]?.toString(),
      memberGender: body["memberGender"]?.toString(),
      dateOfBirth: dateOfBirth,
      memberAge: memberAge,
      memberImage: body["memberImage"]?.toString(),
      packageExpiry: packageExpiry,
    );
    return jsonResponse({"success": true, "data": created}, statusCode: 201);
  });

  router.put("/members/<id>", (Request request, String id) async {
    final memberId = int.tryParse(id);
    if (memberId == null) {
      return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
    }

    final body = await parseJsonBody(request);
    final memberName = body["memberName"]?.toString().trim() ?? "";
    final membershipPackage = body["membershipPackage"]?.toString().trim() ?? "";
    final renewalRaw = body["renewaldate"]?.toString() ?? "";
    if (memberName.isEmpty || membershipPackage.isEmpty || renewalRaw.isEmpty) {
      return jsonResponse(
        {"success": false, "error": "memberName, membershipPackage and renewaldate are required"},
        statusCode: 400,
      );
    }
    final renewalDate = DateTime.tryParse(renewalRaw);
    if (renewalDate == null) {
      return jsonResponse({"success": false, "error": "Invalid renewaldate"}, statusCode: 400);
    }

    // Validate the optional payment before mutating anything.
    String? paymentAmount;
    final payment = body["payment"];
    if (payment is Map<String, dynamic>) {
      final amount = payment["amount"]?.toString().trim() ?? "";
      final amountValue = num.tryParse(amount);
      if (amountValue == null || amountValue <= 0) {
        return jsonResponse(
          {"success": false, "error": "payment.amount must be a positive number"},
          statusCode: 400,
        );
      }
      paymentAmount = amount;
    }

    final packageData = await packages.getPackageByName(membershipPackage);
    if (packageData == null) {
      return jsonResponse({"success": false, "error": "Invalid membership package"}, statusCode: 400);
    }
    final packageExpiry = calculatePackageExpiry(
      startDate: renewalDate,
      packageDuration: packageData["package_duration"]?.toString() ?? "",
    );

    final auth = authFromRequest(request);

    // Renewal and payment must commit or roll back together.
    final renewal = await Database.transaction((session) async {
      final updated = await members.renewMember(
        memberId: memberId,
        memberName: memberName,
        membershipPackage: membershipPackage,
        renewalDate: renewalDate,
        packageExpiry: packageExpiry,
        session: session,
      );
      if (updated == null) return null;

      Map<String, dynamic>? paymentRecord;
      if (paymentAmount != null && payment is Map<String, dynamic>) {
        paymentRecord = await payments.create(
          memberId: memberId,
          amount: paymentAmount,
          method: payment["method"]?.toString().trim().isNotEmpty == true
              ? payment["method"].toString().trim()
              : "cash",
          invoiceRef: payment["invoiceRef"]?.toString(),
          notes: payment["notes"]?.toString(),
          createdBy: auth?.userId,
          session: session,
        );
      }
      return (updated: updated, payment: paymentRecord);
    });

    if (renewal == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }
    return jsonResponse({
      "success": true,
      "data": renewal.updated,
      "payment": ?renewal.payment,
    });
  });

  router.patch("/members/<id>", (Request request, String id) async {
    final memberId = int.tryParse(id);
    if (memberId == null) {
      return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
    }

    final body = await parseJsonBody(request);
    final updates = <String, dynamic>{};

    if (body.containsKey("memberName")) {
      final name = body["memberName"]?.toString().trim() ?? "";
      if (name.isEmpty) {
        return jsonResponse({"success": false, "error": "memberName cannot be empty"}, statusCode: 400);
      }
      updates["member_name"] = name;
    }

    const textFields = {
      "memberPhone": "member_phone",
      "memberEmail": "member_email",
      "memberAddress": "member_address",
      "memberGender": "member_gender",
      "memberImage": "member_image",
    };
    textFields.forEach((key, column) {
      if (body.containsKey(key)) {
        final value = body[key]?.toString().trim();
        updates[column] = (value == null || value.isEmpty) ? null : value;
      }
    });

    if (body.containsKey("dateOfBirth")) {
      final raw = body["dateOfBirth"]?.toString().trim() ?? "";
      if (raw.isEmpty) {
        updates["date_of_birth"] = null;
        updates["member_age"] = null;
      } else {
        final dob = DateTime.tryParse(raw);
        if (dob == null) {
          return jsonResponse({"success": false, "error": "Invalid dateOfBirth"}, statusCode: 400);
        }
        updates["date_of_birth"] = dob;
        updates["member_age"] = calculateAge(dob);
      }
    }

    if (updates.isEmpty) {
      return jsonResponse({"success": false, "error": "No updatable fields provided"}, statusCode: 400);
    }

    final updated = await members.updateMemberDetails(memberId, updates);
    if (updated == null) {
      return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
    }
    return jsonResponse({"success": true, "data": updated});
  });

  router.delete(
    "/members/<id>",
    const Pipeline().addMiddleware(ownerOrAdmin).addHandler((Request request) async {
      final memberId = int.tryParse(request.params["id"] ?? "");
      if (memberId == null) {
        return jsonResponse({"success": false, "error": "Invalid member id"}, statusCode: 400);
      }
      final deleted = await members.deleteMember(memberId);
      if (!deleted) {
        return jsonResponse({"success": false, "error": "Member not found"}, statusCode: 404);
      }
      return jsonResponse({"success": true});
    }),
  );

  return router;
}
