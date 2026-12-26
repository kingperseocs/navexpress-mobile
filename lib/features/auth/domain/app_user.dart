enum UserRole {
  admin('Administrador'),
  warehouse('Almacenero');

  const UserRole(this.label);

  final String label;
}

class AppUser {
  const AppUser({required this.id, required this.name, required this.username, required this.role});

  final int id;
  final String name;
  final String username;
  final UserRole role;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    name: json['name'] as String,
    username: json['username'] as String,
    role: UserRole.values.byName(json['role'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'role': role.name,
  };
}

/// What stays on the phone after signing in. Never the password.
class Session {
  const Session({required this.token, required this.user});

  final String token;
  final AppUser user;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    token: json['token'] as String,
    user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}
