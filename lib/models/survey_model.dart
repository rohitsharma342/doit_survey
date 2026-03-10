import 'question_model.dart';
import 'response_model.dart';

enum SurveyStatus { draft, active, completed }

class SurveyModel {
  final String id;
  final String title;
  final String description;
  final List<QuestionModel> questions;
  final String createdBy;
  final DateTime createdAt;
  final SurveyStatus status;
  final List<SurveyResponseModel> responses;

  SurveyModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
    required this.createdBy,
    required this.createdAt,
    required this.status,
    this.responses = const [],
  });

  factory SurveyModel.fromJson(Map<String, dynamic> json) {
    return SurveyModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      questions: (json['questions'] as List)
          .map((q) => QuestionModel.fromJson(q))
          .toList(),
      createdBy: json['createdBy'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: SurveyStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SurveyStatus.active,
      ),
      responses: json['responses'] != null
          ? (json['responses'] as List)
              .map((r) => SurveyResponseModel.fromJson(r))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'responses': responses.map((r) => r.toJson()).toList(),
    };
  }

  SurveyModel copyWith({
    String? id,
    String? title,
    String? description,
    List<QuestionModel>? questions,
    String? createdBy,
    DateTime? createdAt,
    SurveyStatus? status,
    List<SurveyResponseModel>? responses,
  }) {
    return SurveyModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      questions: questions ?? this.questions,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      responses: responses ?? this.responses,
    );
  }

  int get totalResponses => responses.length;
}