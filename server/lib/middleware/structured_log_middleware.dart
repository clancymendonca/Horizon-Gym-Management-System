import "dart:convert";

import "package:shelf/shelf.dart";

Middleware structuredLogMiddleware() {
  return (innerHandler) {
    return (request) async {
      final start = DateTime.now();
      final response = await innerHandler(request);
      final elapsedMs = DateTime.now().difference(start).inMilliseconds;
      final event = {
        "ts": DateTime.now().toIso8601String(),
        "method": request.method,
        "path": request.requestedUri.path,
        "status": response.statusCode,
        "elapsedMs": elapsedMs,
      };
      print(jsonEncode(event));
      return response;
    };
  };
}
