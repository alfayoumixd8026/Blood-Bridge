import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../constant/app_key.dart';
import 'signup_model.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.bloodType,
    this.city = '',
    this.profileImageUrl = '',
    this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String bloodType;
  final String city;
  final String profileImageUrl;
  final DateTime? createdAt;

  static const bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  factory UserModel.fromFirestore({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final createdAtValue = data['createdAt'];
    return UserModel(
      uid: uid,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      bloodType: data['bloodType'] as String? ?? '',
      city: data['city'] as String? ?? '',
      profileImageUrl: data[AppKey.profileImageUrlField] as String? ?? '',
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'bloodType': bloodType,
      if (city.isNotEmpty) 'city': city,
      AppKey.profileImageUrlField: profileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phoneNumber,
    String? bloodType,
    String? city,
    String? profileImageUrl,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      bloodType: bloodType ?? this.bloodType,
      city: city ?? this.city,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
    );
  }

  factory UserModel.fromSignUp({
    required String uid,
    required SignUpModel signUp,
  }) {
    return UserModel(
      uid: uid,
      fullName: signUp.fullName,
      email: signUp.email,
      phoneNumber: signUp.phoneNumber,
      bloodType: signUp.bloodType,
    );
  }
}
