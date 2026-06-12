import "package:shelf_router/shelf_router.dart";
import "package:shelf/shelf.dart";

import "routes/auth_routes.dart";
import "routes/health_routes.dart";
import "routes/members_routes.dart";
import "routes/packages_routes.dart";
import "routes/attendance_routes.dart";
import "routes/retention_routes.dart";
import "routes/payments_routes.dart";
import "routes/reports_routes.dart";
import "middleware/require_auth.dart";

Router appRouter() {
  final router = Router();
  router.mount("/api/", healthRoutes().call);
  router.mount("/api/", authRoutes().call);
  final protected = const Pipeline().addMiddleware(requireAuth());
  router.mount("/api/", protected.addHandler(membersRoutes().call));
  router.mount("/api/", protected.addHandler(packagesRoutes().call));
  router.mount("/api/", protected.addHandler(attendanceRoutes().call));
  router.mount("/api/", protected.addHandler(retentionRoutes().call));
  router.mount("/api/", protected.addHandler(paymentsRoutes().call));
  router.mount("/api/", protected.addHandler(reportsRoutes().call));
  return router;
}
