import "dart:convert";

import "package:crypto/crypto.dart";

String sha256Token(String raw) {
  final bytes = utf8.encode(raw);
  return sha256.convert(bytes).toString();
}
