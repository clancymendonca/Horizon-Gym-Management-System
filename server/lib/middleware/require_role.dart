import "package:shelf/shelf.dart";

import "../core/json_response.dart";
import "require_auth.dart";

Middleware requireRole(Set<String> allowedRoles) {
  return (innerHandler) {
    return (request) async {
      final auth = authFromRequest(request);
      if (auth == null || !allowedRoles.contains(auth.role)) {
        return jsonResponse(
          {"success": false, "error": "Forbidden"},
          statusCode: 403,
        );
      }
      return innerHandler(request);
    };
  };
}
