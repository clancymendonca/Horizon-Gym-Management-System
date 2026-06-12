import "dart:io";

import "package:shelf/shelf.dart";

import "../core/json_response.dart";

Middleware errorMiddleware() {
  return (innerHandler) {
    return (request) async {
      try {
        return await innerHandler(request);
      } on FormatException catch (e) {
        return jsonResponse(
          {"success": false, "error": e.message},
          statusCode: 400,
        );
      } on StateError catch (e) {
        return jsonResponse(
          {"success": false, "error": e.message},
          statusCode: 500,
        );
      } catch (error, stackTrace) {
        stderr.writeln(
          "Unhandled error on ${request.method} ${request.requestedUri.path}: "
          "$error\n$stackTrace",
        );
        return jsonResponse(
          {"success": false, "error": "Internal server error"},
          statusCode: 500,
        );
      }
    };
  };
}
