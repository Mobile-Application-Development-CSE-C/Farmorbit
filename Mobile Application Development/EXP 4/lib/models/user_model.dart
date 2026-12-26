class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneNumber = '',
    this.location = '',
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String phoneNumber;
  final String location;
  final DateTime? createdAt;

  bool get isFarmer => role == 'farmer';
  bool get isOwner => role == 'owner';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        fullName: (json['fullName'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
        phoneNumber: (json['phoneNumber'] ?? '').toString(),
        location: (json['location'] ?? '').toString(),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role,
        'phoneNumber': phoneNumber,
        'location': location,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}
