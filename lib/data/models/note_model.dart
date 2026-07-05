class NoteModel {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static List<NoteModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => NoteModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toCreateJson() {
    return {'title': title, 'body': body};
  }

  Map<String, dynamic> toUpdateJson() {
    return {'title': title, 'body': body};
  }
}
