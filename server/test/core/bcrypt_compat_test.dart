import "package:bcrypt/bcrypt.dart";
import "package:test/test.dart";

void main() {
  group("bcrypt seed compatibility", () {
    // Seeds hash passwords with pgcrypto's crypt(..., gen_salt('bf')),
    // which produces $2a$ hashes. Login verifies with BCrypt.checkpw,
    // so $2a$ hashes must validate.
    test("checkpw accepts \$2a\$ hashes (pgcrypto gen_salt('bf') format)", () {
      final salt = BCrypt.gensalt(logRounds: 6);
      expect(salt, startsWith(r"$2a$"));
      final hash = BCrypt.hashpw("admin123", salt);
      expect(BCrypt.checkpw("admin123", hash), isTrue);
      expect(BCrypt.checkpw("wrong-password", hash), isFalse);
    });
  });
}
