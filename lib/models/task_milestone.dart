class TaskMilestone {
  final int id;
  final String title;
  final String? description;
  final DateTime dueDate;
  final String? category;
  final bool isCompleted;
  final int supervisorId;

  TaskMilestone({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    this.category,
    required this.isCompleted,
    required this.supervisorId,
  });

  factory TaskMilestone.fromJson(Map<String, dynamic> json) {
    return TaskMilestone(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : DateTime.now(),
      category: json['category'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      supervisorId: json['supervisorId'] as int? ?? 0,
    );
  }
}
