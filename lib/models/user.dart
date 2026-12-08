class User {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  String getInitials() {
    if (name.isEmpty) {
      return '?';
    }

    return name[0].toUpperCase();
  }
}