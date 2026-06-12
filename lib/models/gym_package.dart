class GymPackage {
  final int packageId;
  final String packageName;
  final String packageDuration;
  final String packagePrice;

  const GymPackage({
    required this.packageId,
    required this.packageName,
    required this.packageDuration,
    required this.packagePrice,
  });

  factory GymPackage.fromJson(Map<String, dynamic> json) {
    return GymPackage(
      packageId: (json["packageid"] as num?)?.toInt() ?? 0,
      packageName: json["package_name"]?.toString() ?? "",
      packageDuration: json["package_duration"]?.toString() ?? "",
      packagePrice: json["package_price"]?.toString() ?? "",
    );
  }
}
