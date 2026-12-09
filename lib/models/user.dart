class User {
 final String name;
 final String nim;
 final String email;
 final int age;
 final String role;
  final String? phone;


 const User({
 required this.name,
 required this.nim,
 required this.email,
 required this.age,
 required this.role,
 this.phone
 });
  User copyWith({
    String? name,
    String? email,
    int? age,
    String? role,
    String? phone,
  }) {
    return User(
      name: name ?? this.name,
      nim: nim,
      email: email ?? this.email,
      age: age ?? this.age,
      role: role ?? this.role,
      phone: phone ?? this.phone,
    );
  }
  String get greeting => 'Hello, $name!';
  String get phoneDisplay => phone ?? 'Belum diisi';
  bool get isAdult => age >= 18;
  bool get isProfileComplete {
    return name.isNotEmpty &&
        email.isNotEmpty &&
        nim.isNotEmpty &&
        phone != null &&
        phone!.isNotEmpty;
  }

  String get profileStatus {
    if (isProfileComplete) {
      return 'Profil lengkap';
    }
    return 'Profil belum lengkap';
  }

  Map<String, Object?> toMap() => {
    'nim': nim,
    'name': name,
    'email': email,
    'age': age,
    'role': role,
  };
  factory User.fromMap(Map<String, Object?> map) => User(
    name: map['name'] as String,
    nim: map['nim'] as String,
    email: map['email'] as String,
    age: (map['age'] as num).toInt(),
    role: map['role'] as String,
  );
}
