/// Computes the expiry date for a package duration such as "1 MONTH" or
/// "3 MONTHS". Throws a [FormatException] (surfaced as HTTP 400) when the
/// duration cannot be parsed, instead of silently producing a same-day expiry.
DateTime calculatePackageExpiry({
  required DateTime startDate,
  required String packageDuration,
}) {
  final match = RegExp(r"(\d+)\s*MONTH", caseSensitive: false).firstMatch(
    packageDuration,
  );
  final months = int.tryParse(match?.group(1) ?? "");
  if (months == null || months <= 0) {
    throw FormatException(
      'Invalid package duration "$packageDuration"; expected e.g. "1 MONTH"',
    );
  }

  return DateTime(
    startDate.year,
    startDate.month + months,
    startDate.day,
  );
}

int? calculateAge(DateTime? dateOfBirth) {
  if (dateOfBirth == null) return null;
  final now = DateTime.now();
  var age = now.year - dateOfBirth.year;
  final beforeBirthday =
      now.month < dateOfBirth.month ||
      (now.month == dateOfBirth.month && now.day < dateOfBirth.day);
  if (beforeBirthday) age--;
  return age;
}
