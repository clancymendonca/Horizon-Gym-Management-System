import "package:horizon_gym_server/core/package_expiry.dart";
import "package:test/test.dart";

void main() {
  group("calculatePackageExpiry", () {
    test("adds one month from duration", () {
      final start = DateTime(2026, 1, 10);
      final expiry = calculatePackageExpiry(
        startDate: start,
        packageDuration: "1 MONTH",
      );
      expect(expiry.year, 2026);
      expect(expiry.month, 2);
      expect(expiry.day, 10);
    });

    test("adds three months from duration", () {
      final start = DateTime(2026, 1, 10);
      final expiry = calculatePackageExpiry(
        startDate: start,
        packageDuration: "3 MONTHS",
      );
      expect(expiry.year, 2026);
      expect(expiry.month, 4);
      expect(expiry.day, 10);
    });

    test("throws on unparseable duration instead of same-day expiry", () {
      expect(
        () => calculatePackageExpiry(
          startDate: DateTime(2026, 1, 10),
          packageDuration: "lifetime",
        ),
        throwsFormatException,
      );
    });

    test("throws on zero-month duration", () {
      expect(
        () => calculatePackageExpiry(
          startDate: DateTime(2026, 1, 10),
          packageDuration: "0 MONTH",
        ),
        throwsFormatException,
      );
    });
  });

  group("calculateAge", () {
    test("returns null for null dob", () {
      expect(calculateAge(null), isNull);
    });

    test("returns positive age for valid dob", () {
      final age = calculateAge(DateTime(2000, 5, 1));
      expect(age, isNotNull);
      expect(age!, greaterThan(0));
    });
  });
}
