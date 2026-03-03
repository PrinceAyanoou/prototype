class User {
  final String id;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final String gender;
  final String? npi;
  final DateTime? dateOfBirth;
  final String? placeOfBirth;
  final String? phone;
  final String? residence;
  final String? diploma;
  final String? position;
  final String? profession;
  final String? photoUrl;
  final bool isActive;

  User({
    required this.id,
    required this.email,
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.gender,
    this.npi,
    this.dateOfBirth,
    this.placeOfBirth,
    this.phone,
    this.residence,
    this.diploma,
    this.position,
    this.profession,
    this.photoUrl,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      role: json['role'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      gender: json['gender'],
      npi: json['npi'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      placeOfBirth: json['placeOfBirth'],
      phone: json['phone'],
      residence: json['residence'],
      diploma: json['diploma'],
      position: json['position'],
      profession: json['profession'],
      photoUrl: json['photoUrl'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'firstName': firstName,
      'lastName': lastName,
      'gender': gender,
      'npi': npi,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'placeOfBirth': placeOfBirth,
      'phone': phone,
      'residence': residence,
      'diploma': diploma,
      'position': position,
      'profession': profession,
      'photoUrl': photoUrl,
      'isActive': isActive,
    };
  }

  String get fullName => '$firstName $lastName';
}
