import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId; // Document ID [cite: 13]
  final String email; 
  final String fullName; 
  final String phoneNumber; 
  final String address; 
  final DateTime createdAt; 
  final String role; // "student", "teacher", "admin" [cite: 19]

  // Constructor với named parameters [cite: 64]
  UserModel({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.createdAt,
    required this.role,
  });

  // Implement fromMap() [cite: 63]
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      userId: id,
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      role: map['role'] ?? 'student',
    );
  }

  // Implement toMap() [cite: 63]
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'role': role,
    };
  }
}