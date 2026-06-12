import "package:horizon_gym_server/core/token_hash.dart";
import "package:test/test.dart";

void main() {
  test("sha256Token returns deterministic hash", () {
    final a = sha256Token("abc123");
    final b = sha256Token("abc123");
    expect(a, b);
    expect(a.length, 64);
  });
}
