class LearningMaterial {
  final String id;
  final String title;
  final String description;
  final String category;
  final String type; // e.g., PDF, Image, Video, HPL
  final String url; // placeholder or asset path

  LearningMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.url,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'type': type,
      'url': url,
    };
  }

  factory LearningMaterial.fromJson(Map<String, dynamic> json) {
    return LearningMaterial(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      type: json['type'],
      url: json['url'],
    );
  }
} 