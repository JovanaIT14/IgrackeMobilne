enum UserRole { customer, admin }

class UserModel {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final UserRole role;

  String get fullName => '$firstName $lastName';
}
