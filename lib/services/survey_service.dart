import '../models/survey_model.dart';
import '../models/question_model.dart';
import '../models/response_model.dart';
import 'package:uuid/uuid.dart';

class SurveyService {
  static final Uuid _uuid = const Uuid();
  
  static final List<SurveyModel> _surveys = [
    SurveyModel(
      id: '1',
      title: 'Basic Literacy Assessment',
      description: 'Assess basic reading and writing skills in the community',
      questions: [
        QuestionModel(
          id: 'q1',
          text: 'Can you read a simple sentence in your local language?',
          type: QuestionType.multipleChoice,
          options: ['Yes, fluently', 'Yes, with difficulty', 'No'],
        ),
        QuestionModel(
          id: 'q2',
          text: 'Can you write your own name?',
          type: QuestionType.multipleChoice,
          options: ['Yes', 'No'],
        ),
        QuestionModel(
          id: 'q3',
          text: 'How many years of formal education have you completed?',
          type: QuestionType.multipleChoice,
          options: ['None', '1-5 years', '6-10 years', 'More than 10 years'],
        ),
        QuestionModel(
          id: 'q4',
          text: 'What challenges do you face in learning to read and write?',
          type: QuestionType.text,
        ),
      ],
      createdBy: 'admin@doit.com',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      status: SurveyStatus.active,
      responses: [
        SurveyResponseModel(
          id: 'r1',
          surveyId: '1',
          respondentId: '2',
          respondentName: 'Ravi Kumar',
          answers: [
            AnswerModel(questionId: 'q1', answer: 'Yes, with difficulty'),
            AnswerModel(questionId: 'q2', answer: 'Yes'),
            AnswerModel(questionId: 'q3', answer: '1-5 years'),
            AnswerModel(questionId: 'q4', answer: 'No books available in village'),
          ],
          submittedAt: DateTime.now().subtract(const Duration(days: 25)),
        ),
        SurveyResponseModel(
          id: 'r2',
          surveyId: '1',
          respondentId: '3',
          respondentName: 'Priya Sharma',
          answers: [
            AnswerModel(questionId: 'q1', answer: 'Yes, fluently'),
            AnswerModel(questionId: 'q2', answer: 'Yes'),
            AnswerModel(questionId: 'q3', answer: '6-10 years'),
            AnswerModel(questionId: 'q4', answer: 'Time constraints due to work'),
          ],
          submittedAt: DateTime.now().subtract(const Duration(days: 20)),
        ),
        SurveyResponseModel(
          id: 'r3',
          surveyId: '1',
          respondentId: '4',
          respondentName: 'Amit Singh',
          answers: [
            AnswerModel(questionId: 'q1', answer: 'No'),
            AnswerModel(questionId: 'q2', answer: 'No'),
            AnswerModel(questionId: 'q3', answer: 'None'),
            AnswerModel(questionId: 'q4', answer: 'Never had opportunity to go to school'),
          ],
          submittedAt: DateTime.now().subtract(const Duration(days: 15)),
        ),
      ],
    ),
    SurveyModel(
      id: '2',
      title: 'Digital Literacy Survey',
      description: 'Evaluate digital skills and technology access',
      questions: [
        QuestionModel(
          id: 'q1',
          text: 'Do you own a smartphone?',
          type: QuestionType.multipleChoice,
          options: ['Yes', 'No', 'Shared with family'],
        ),
        QuestionModel(
          id: 'q2',
          text: 'Can you use mobile apps for basic tasks?',
          type: QuestionType.multipleChoice,
          options: ['Yes, independently', 'Yes, with help', 'No'],
        ),
        QuestionModel(
          id: 'q3',
          text: 'Have you ever used the internet?',
          type: QuestionType.multipleChoice,
          options: ['Yes, regularly', 'Yes, occasionally', 'Never'],
        ),
      ],
      createdBy: 'admin@doit.com',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      status: SurveyStatus.active,
      responses: [
        SurveyResponseModel(
          id: 'r4',
          surveyId: '2',
          respondentId: '2',
          respondentName: 'Sunita Devi',
          answers: [
            AnswerModel(questionId: 'q1', answer: 'Shared with family'),
            AnswerModel(questionId: 'q2', answer: 'Yes, with help'),
            AnswerModel(questionId: 'q3', answer: 'Yes, occasionally'),
          ],
          submittedAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
      ],
    ),
    SurveyModel(
      id: '3',
      title: 'Educational Resources Survey',
      description: 'Identify educational resource availability and needs',
      questions: [
        QuestionModel(
          id: 'q1',
          text: 'Is there a school within 2km of your home?',
          type: QuestionType.multipleChoice,
          options: ['Yes', 'No'],
        ),
        QuestionModel(
          id: 'q2',
          text: 'Do you have access to books at home?',
          type: QuestionType.multipleChoice,
          options: ['Many books', 'Few books', 'No books'],
        ),
        QuestionModel(
          id: 'q3',
          text: 'What educational resources would help you most?',
          type: QuestionType.text,
        ),
      ],
      createdBy: 'admin@doit.com',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      status: SurveyStatus.active,
      responses: [],
    ),
  ];

  Future<List<SurveyModel>> getAllSurveys() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_surveys);
  }

  Future<List<SurveyModel>> getSurveysForUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _surveys.where((s) => s.status == SurveyStatus.active).toList();
  }

  Future<SurveyModel?> getSurveyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _surveys.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> createSurvey(SurveyModel survey) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newSurvey = survey.copyWith(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
    );
    _surveys.add(newSurvey);
    return true;
  }

  Future<bool> updateSurvey(SurveyModel survey) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _surveys.indexWhere((s) => s.id == survey.id);
    if (index != -1) {
      _surveys[index] = survey;
      return true;
    }
    return false;
  }

  Future<bool> submitResponse(String surveyId, SurveyResponseModel response) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _surveys.indexWhere((s) => s.id == surveyId);
    if (index != -1) {
      final survey = _surveys[index];
      final newResponse = SurveyResponseModel(
        id: _uuid.v4(),
        surveyId: surveyId,
        respondentId: response.respondentId,
        respondentName: response.respondentName,
        answers: response.answers,
        submittedAt: DateTime.now(),
      );
      _surveys[index] = survey.copyWith(
        responses: [...survey.responses, newResponse],
      );
      return true;
    }
    return false;
  }

  Future<bool> deleteSurvey(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _surveys.removeWhere((s) => s.id == id);
    return true;
  }
}