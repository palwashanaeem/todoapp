class UserModel {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.createdAt,
  });

  factory UserModel.fromFirebase(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      createdAt: data['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt,
    };
  }
}
