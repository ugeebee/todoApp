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

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      uuid: json['uuid'],
      title: json['title'],
      description: json['description'],
      iscompleted: json['is_completed'] == 1 || json['is_completed'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'description': description ?? '',
      'iscompleted': iscompleted,
    };
  }
}