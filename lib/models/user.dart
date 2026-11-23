class User {
  final String name;
  final String email;
  final String password;
  final int age;
  final String role;
  final String nim;
  final String? phone;
  const User({
    required this.name,
    required this.email,
    required this.password,
    required this.age,
    required this.role,
    required this.nim,
    this.phone,
  });

  User copyWith({String? name, String? email, int? age, String? role}) {
    return User(
      name: name ?? this.name,
      nim: nim,
      email: email ?? this.email,
      password: password,
      age: age ?? this.age,
      role: role ?? this.role,
    );
  }

  String get greeting => 'Hello, $name!';
  String get phoneDisplay => phone ?? 'Belum diisi';
  bool get isAdult => age >= 18;
  bool get isProfileComplete {
    return name.isNotEmpty &&
        email.isNotEmpty &&
        phone != null &&
        nim.isNotEmpty &&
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
    'password': password,
    'age': age,
    'role': role,
  };
  factory User.fromMap(Map<String, Object?> map) => User(
    name: map['name'] as String,
    nim: map['nim'] as String,
    email: map['email'] as String,
    password: map['password'] as String,
    age: map['age'] as int,
    role: map['role'] as String,
  );
}
