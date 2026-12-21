import 'model_utils.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.hourlyRate,
    required this.isActive,
    required this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String role;
  final double hourlyRate;
  final bool isActive;
  final DateTime createdAt;

  factory UserModel.fromMap(Map<String, dynamic> map, [String? documentId]) {
    return UserModel(
      uid: documentId ?? map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? 'member',
      hourlyRate: ModelUtils.doubleFrom(map['hourlyRate']),
      isActive: map['isActive'] as bool? ?? true,
      createdAt: ModelUtils.dateTimeFrom(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role,
      'hourlyRate': hourlyRate,
      'isActive': isActive,
      'createdAt': ModelUtils.dateTimeTo(createdAt),
    };
  }
}
