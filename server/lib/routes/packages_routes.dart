import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../config/database.dart";
import "../core/json_response.dart";
import "../core/request_body.dart";
import "../data/package_repository.dart";
import "../middleware/require_role.dart";

final _durationPattern = RegExp(r"^\s*\d+\s*MONTHS?\s*$", caseSensitive: false);

Router packagesRoutes() {
  final router = Router();
  final repo = PackageRepository();
  final ownerOrAdmin = requireRole({"owner", "admin"});

  router.get("/packages", (Request request) async {
    final data = await repo.listPackages();
    return jsonResponse({"success": true, "data": data});
  });

  router.post(
    "/packages",
    const Pipeline().addMiddleware(ownerOrAdmin).addHandler((Request request) async {
      final body = await parseJsonBody(request);
      final packageName = body["packageName"]?.toString().trim() ?? "";
      final packagePrice = body["packagePrice"]?.toString().trim() ?? "";
      final packageDuration = body["packageDuration"]?.toString().trim() ?? "";
      if (packageName.isEmpty || packagePrice.isEmpty || packageDuration.isEmpty) {
        return jsonResponse(
          {"success": false, "error": "packageName, packagePrice and packageDuration are required"},
          statusCode: 400,
        );
      }
      final validationError = _validatePackageFields(packagePrice, packageDuration);
      if (validationError != null) return validationError;

      final existing = await repo.getPackageByName(packageName);
      if (existing != null) {
        return jsonResponse(
          {"success": false, "error": "A package with this name already exists"},
          statusCode: 409,
        );
      }

      final data = await repo.createPackage(
        packageName: packageName,
        packagePrice: packagePrice,
        packageDuration: packageDuration,
      );
      return jsonResponse({"success": true, "data": data}, statusCode: 201);
    }),
  );

  router.put(
    "/packages/<id>",
    const Pipeline().addMiddleware(ownerOrAdmin).addHandler((Request request) async {
      final packageId = int.tryParse(request.params["id"] ?? "");
      if (packageId == null) {
        return jsonResponse({"success": false, "error": "Invalid package id"}, statusCode: 400);
      }

      final body = await parseJsonBody(request);
      final packageName = body["packageName"]?.toString().trim() ?? "";
      final packagePrice = body["packagePrice"]?.toString().trim() ?? "";
      final packageDuration = body["packageDuration"]?.toString().trim() ?? "";
      if (packageName.isEmpty || packagePrice.isEmpty || packageDuration.isEmpty) {
        return jsonResponse(
          {"success": false, "error": "packageName, packagePrice and packageDuration are required"},
          statusCode: 400,
        );
      }
      final validationError = _validatePackageFields(packagePrice, packageDuration);
      if (validationError != null) return validationError;

      final existing = await repo.getPackageById(packageId);
      if (existing == null) {
        return jsonResponse({"success": false, "error": "Package not found"}, statusCode: 404);
      }

      final sameName = await repo.getPackageByName(packageName);
      if (sameName != null && (sameName["packageid"] as num?)?.toInt() != packageId) {
        return jsonResponse(
          {"success": false, "error": "A package with this name already exists"},
          statusCode: 409,
        );
      }

      final oldName = existing["package_name"]?.toString() ?? "";
      // Rename and member re-pointing must commit together so renewals keep
      // resolving the package by name.
      final data = await Database.transaction((session) async {
        final updated = await repo.updatePackage(
          packageId: packageId,
          packageName: packageName,
          packagePrice: packagePrice,
          packageDuration: packageDuration,
          session: session,
        );
        if (updated != null && oldName.toLowerCase() != packageName.toLowerCase()) {
          await repo.reassignMembers(
            fromName: oldName,
            toName: packageName,
            session: session,
          );
        }
        return updated;
      });
      if (data == null) {
        return jsonResponse({"success": false, "error": "Package not found"}, statusCode: 404);
      }
      return jsonResponse({"success": true, "data": data});
    }),
  );

  router.delete(
    "/packages/<id>",
    const Pipeline().addMiddleware(ownerOrAdmin).addHandler((Request request) async {
      final packageId = int.tryParse(request.params["id"] ?? "");
      if (packageId == null) {
        return jsonResponse({"success": false, "error": "Invalid package id"}, statusCode: 400);
      }

      final existing = await repo.getPackageById(packageId);
      if (existing == null) {
        return jsonResponse({"success": false, "error": "Package not found"}, statusCode: 404);
      }

      final inUse = await repo.countMembersUsingPackage(
        existing["package_name"]?.toString() ?? "",
      );
      if (inUse > 0) {
        return jsonResponse(
          {
            "success": false,
            "error": "Cannot delete: $inUse member(s) are on this package",
          },
          statusCode: 409,
        );
      }

      await repo.deletePackage(packageId);
      return jsonResponse({"success": true});
    }),
  );

  return router;
}

Response? _validatePackageFields(String packagePrice, String packageDuration) {
  final price = num.tryParse(packagePrice);
  if (price == null || price < 0) {
    return jsonResponse(
      {"success": false, "error": "packagePrice must be a non-negative number"},
      statusCode: 400,
    );
  }
  if (!_durationPattern.hasMatch(packageDuration)) {
    return jsonResponse(
      {"success": false, "error": 'packageDuration must be like "1 MONTH" or "3 MONTHS"'},
      statusCode: 400,
    );
  }
  return null;
}
