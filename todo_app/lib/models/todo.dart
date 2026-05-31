class Todo {
  final String uuid;
  final String title;
  final String? description;
  bool iscompleted;

  Todo({
    required this.uuid,
    required this.title,
    this.description,
    this.iscompleted = false,
  });

  // Convert a JSON map to a Todo object (for GET requests)
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      uuid: json['uuid'],
      title: json['title'],
      description: json['description'],
      // MySQL sometimes returns tinyint (0/1) instead of true/false
      iscompleted: json['is_completed'] == 1 || json['is_completed'] == true,
    );
  }

  // Convert a Todo object to a JSON map (for POST requests)
  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'description': description ?? '',
      'iscompleted': iscompleted,
    };
  }
}