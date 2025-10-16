class RecordItem {
  final String id;
  final String title;
  final String status; // e.g., Completed, In Progress, Assigned
  final String progress; // e.g., 75%
  final DateTime date;

  RecordItem({
    required this.id,
    required this.title,
    required this.status,
    required this.progress,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'status': status,
      'progress': progress,
      'date': date.toIso8601String(),
    };
  }

  factory RecordItem.fromJson(Map<String, dynamic> json) {
    return RecordItem(
      id: json['id'],
      title: json['title'],
      status: json['status'],
      progress: json['progress'],
      date: DateTime.parse(json['date']),
    );
  }
} 