class Mechanics {
  final String id;
  final String contactNum;
  final String mechanicName;
  final String profileImg;

  Mechanics({
    required this.id,
    required this.contactNum,
    required this.mechanicName,
    required this.profileImg,
  });

  factory Mechanics.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    return Mechanics(
      id: documentId,
      contactNum: data['contactNum'] ?? '',
      mechanicName: data['mechanicName'] ?? '',
      profileImg: "assets/images/${data['profileImg'] ?? 'default.jpeg'}",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contactNum': contactNum,
      'mechanicName': mechanicName,
      'profileImg': profileImg.split('/').last,
    };
  }
}
