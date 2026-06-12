import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";

Router healthRoutes() {
  final router = Router();
  router.get("/health", (Request request) {
    return jsonResponse({"success": true, "message": "ok"});
  });
  return router;
}
