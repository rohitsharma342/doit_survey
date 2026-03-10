enum QuestionType { text, multipleChoice }

class QuestionModel {
  final String id;
  final String text;
  final QuestionType type;
  final List<String>? options;

  QuestionModel({
    required this.id,
    required this.text,
    required this.type,
    this.options,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      text: json['text'] as String,
      type: json['type'] == 'multipleChoice'
          ? QuestionType.multipleChoice
          : QuestionType.text,
      options: json['options'] != null
          ? List<String>.from(json['options'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'type': type == QuestionType.multipleChoice ? 'multipleChoice' : 'text',
      'options': options,
    };
  }

  QuestionModel copyWith({
    String? id,
    String? text,
    QuestionType? type,
    List<String>? options,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      text: text ?? this.text,
      type: type ?? this.type,
      options: options ?? this.options,
    );
  }
}