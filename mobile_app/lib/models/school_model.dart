class School {
  final String id;
  final String schoolCode;
  final String name;
  final String? poBox;
  final String city;
  final String founderName;
  final String email;
  final String phone;
  final String? description;
  final String? photoUrl;
  final DateTime createdAt;

  School({
    required this.id,
    required this.schoolCode,
    required this.name,
    this.poBox,
    required this.city,
    required this.founderName,
    required this.email,
    required this.phone,
    this.description,
    this.photoUrl,
    required this.createdAt,
  });

  factory School.fromJson(Map<String, dynamic> json) {
    return School(
      id: json['id'],
      schoolCode: json['schoolCode'],
      name: json['name'],
      poBox: json['poBox'],
      city: json['city'],
      founderName: json['founderName'],
      email: json['email'],
      phone: json['phone'],
      description: json['description'],
      photoUrl: json['photoUrl'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolCode': schoolCode,
      'name': name,
      'poBox': poBox,
      'city': city,
      'founderName': founderName,
      'email': email,
      'phone': phone,
      'description': description,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
