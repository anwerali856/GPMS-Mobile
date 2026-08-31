class Supervisor {
  final int id;
  final String name;
  final String email;

  Supervisor({
    required this.id,
    required this.name,
    required this.email,
  });

  factory Supervisor.fromJson(Map<String, dynamic> json) {
    return Supervisor(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}
