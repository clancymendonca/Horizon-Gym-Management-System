import "dart:convert";

import "package:shelf/shelf.dart";

Future<Map<String, dynamic>> parseJsonBody(Request request) async {
  final body = await request.readAsString();
  if (body.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException("Body must be a JSON object");
  }
  return decoded;
}
