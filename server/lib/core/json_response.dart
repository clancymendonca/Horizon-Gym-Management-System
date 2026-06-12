import "dart:convert";

import "package:shelf/shelf.dart";

Response jsonResponse(
  Map<String, dynamic> body, {
  int statusCode = 200,
}) {
  return Response(
    statusCode,
    body: jsonEncode(
      body,
      toEncodable: (value) =>
          value is DateTime ? value.toIso8601String() : value.toString(),
    ),
    headers: const {"content-type": "application/json"},
  );
}
