class TaskSubmission {
  final int id;
  final String title;
  final String description;
  final String imagePath;
  final int studentId;
  final int milestoneId;
  final DateTime submissionDate;
  final int? score;
  final String? feedback;
  final String status;

  TaskSubmission({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.studentId,
    required this.milestoneId,
    required this.submissionDate,
    this.score,
    this.feedback,
    required this.status,
  });

  factory TaskSubmission.fromJson(Map<String, dynamic> json) {
    // Support both 'score' and 'grade' field names from API
    int? parseScore() {
      final raw = json['score'] ?? json['grade'] ?? json['evaluation'];
      if (raw == null) return null;
      if (raw is int) return raw;
      if (raw is double) return raw.toInt();
      if (raw is String && raw.isNotEmpty) return int.tryParse(raw);
      return null;
    }

    return TaskSubmission(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      studentId: json['studentId'] as int? ?? 0,
      milestoneId: json['milestoneId'] ?? json['taskMilestoneId'] ?? 0,
      submissionDate: json['submissionDate'] != null
          ? DateTime.tryParse(json['submissionDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      score: parseScore(),
      feedback: json['feedback'] as String?,
      status: json['status'] as String? ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'studentId': studentId,
      'milestoneId': milestoneId,
      'submissionDate': submissionDate.toIso8601String(),
      'score': score,
      'feedback': feedback,
      'status': status,
    };
  }
}
