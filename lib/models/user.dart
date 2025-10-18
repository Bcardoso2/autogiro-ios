class User {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? cpf;
  final double credits;
  final String role;
  final bool termsAccepted;
  final DateTime? termsAcceptedAt;

  User({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.cpf,
    required this.credits,
    required this.role,
    this.termsAccepted = false,
    this.termsAcceptedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      cpf: json['cpf'],
      credits: (json['credits'] ?? 0).toDouble(),
      role: json['role'] ?? 'customer',
      termsAccepted: json['terms_accepted'] ?? false,
      termsAcceptedAt: json['terms_accepted_at'] != null 
          ? DateTime.parse(json['terms_accepted_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'cpf': cpf,
      'credits': credits,
      'role': role,
      'terms_accepted': termsAccepted,
      'terms_accepted_at': termsAcceptedAt?.toIso8601String(),
    };
  }
}