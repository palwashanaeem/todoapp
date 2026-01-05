
// models/user_model.dart
class UserModel {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? name;
  final DateTime? createdAt;
  final bool isProfileComplete;

  UserModel({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.name,
    this.createdAt,
    this.isProfileComplete = false,
  });

  factory UserModel.fromFirebase(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      name: data['name'],
      createdAt: data['createdAt']?.toDate(),
      isProfileComplete: data['isProfileComplete'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'phoneNumber': phoneNumber,
      'name': name,
      'createdAt': createdAt,
      'isProfileComplete': isProfileComplete,
    };
  }
}