class AnswerModel {
  final String questionId;
  final String answer;

  AnswerModel({
    required this.questionId,
    required this.answer,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      questionId: json['questionId'] as String,
      answer: json['answer'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'answer': answer,
    };
  }
}

class SurveyResponseModel {
  final String id;
  final String surveyId;
  final String respondentId;
  final String respondentName;
  final List<AnswerModel> answers;
  final DateTime submittedAt;

  SurveyResponseModel({
    required this.id,
    required this.surveyId,
    required this.respondentId,
    required this.respondentName,
    required this.answers,
    required this.submittedAt,
  });

  factory SurveyResponseModel.fromJson(Map<String, dynamic> json) {
    return SurveyResponseModel(
      id: json['id'] as String,
      surveyId: json['surveyId'] as String,
      respondentId: json['respondentId'] as String,
      respondentName: json['respondentName'] as String,
      answers: (json['answers'] as List)
          .map((a) => AnswerModel.fromJson(a))
          .toList(),
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surveyId': surveyId,
      'respondentId': respondentId,
      'respondentName': respondentName,
      'answers': answers.map((a) => a.toJson()).toList(),
      'submittedAt': submittedAt.toIso8601String(),
    };
  }
}