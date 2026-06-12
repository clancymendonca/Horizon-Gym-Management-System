class Member {
  final int memberId;
  final String memberName;
  final String? joinDate;
  final String membershipPackage;
  final String? memberPhone;
  final String? memberEmail;
  final String? memberAddress;
  final String? memberGender;
  final String? dateOfBirth;
  final int? memberAge;
  final String? memberImage;
  final String? packageExpiry;

  const Member({
    required this.memberId,
    required this.memberName,
    this.joinDate,
    required this.membershipPackage,
    this.memberPhone,
    this.memberEmail,
    this.memberAddress,
    this.memberGender,
    this.dateOfBirth,
    this.memberAge,
    this.memberImage,
    this.packageExpiry,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      memberId: (json["memberId"] as num?)?.toInt() ?? 0,
      memberName: json["memberName"]?.toString() ?? "",
      joinDate: json["joinDate"]?.toString(),
      membershipPackage: json["membershipPackage"]?.toString() ?? "",
      memberPhone: json["memberPhone"]?.toString(),
      memberEmail: json["memberEmail"]?.toString(),
      memberAddress: json["memberAddress"]?.toString(),
      memberGender: json["memberGender"]?.toString(),
      dateOfBirth: json["dateOfBirth"]?.toString(),
      memberAge: (json["memberAge"] as num?)?.toInt(),
      memberImage: json["memberImage"]?.toString(),
      packageExpiry: json["packageExpiry"]?.toString(),
    );
  }
}
