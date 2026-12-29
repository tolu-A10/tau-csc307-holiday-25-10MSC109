class Note {
  final String id;
  final String title;
  final String content;
  final bool isTask;
  final bool isPinned;
  final bool isCompleted;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.isTask,
    this.isPinned = false,
    this.isCompleted = false,
    required this.updatedAt,
  });

  Note copyWith({
    String? title,
    String? content,
    bool? isTask,
    bool? isPinned,
    bool? isCompleted,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      isTask: isTask ?? this.isTask,
      isPinned: isPinned ?? this.isPinned,
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'isTask': isTask,
      'isPinned': isPinned,
      'isCompleted': isCompleted,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      isTask: json['isTask'],
      isPinned: json['isPinned'] ?? false,
      isCompleted: json['isCompleted'] ?? false,
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
