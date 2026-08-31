class Student {
  final int id;
  final String name;
  final String email;
  final int supervisorId;
  final String projectTitle;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.supervisorId,
    required this.projectTitle,
  });

  /// Returns the name with each word capitalized (e.g. "ibrahim ali" → "Ibrahim Ali")
  String get capitalizedName => name
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  factory Student.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'] as String? ?? '';
    // Capitalize every word
    final capitalized = rawName
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    return Student(
      id: json['id'] as int? ?? 0,
      name: capitalized,
      email: json['email'] as String? ?? '',
      supervisorId: json['supervisorId'] as int? ?? 0,
      projectTitle: json['projectTitle'] as String? ?? '',
    );
  }
}

