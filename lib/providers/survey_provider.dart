import 'package:flutter/foundation.dart';
import '../models/survey_model.dart';
import '../models/response_model.dart';
import '../services/survey_service.dart';

enum SurveyStatus { initial, loading, loaded, error }

class SurveyProvider extends ChangeNotifier {
  final SurveyService _surveyService = SurveyService();
  
  List<SurveyModel> _surveys = [];
  List<SurveyModel> _filteredSurveys = [];
  SurveyStatus _status = SurveyStatus.initial;
  String _errorMessage = '';
  String _searchQuery = '';

  List<SurveyModel> get surveys => _filteredSurveys.isEmpty && _searchQuery.isEmpty 
      ? _surveys 
      : _filteredSurveys;
  SurveyStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  Future<void> loadSurveys({bool isAdmin = false}) async {
    _status = SurveyStatus.loading;
    notifyListeners();

    try {
      if (isAdmin) {
        _surveys = await _surveyService.getAllSurveys();
      } else {
        _surveys = await _surveyService.getSurveysForUser('');
      }
      _filteredSurveys = [];
      _searchQuery = '';
      _status = SurveyStatus.loaded;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load surveys';
      _status = SurveyStatus.error;
      notifyListeners();
    }
  }

  void searchSurveys(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredSurveys = [];
    } else {
      _filteredSurveys = _surveys.where((survey) {
        return survey.title.toLowerCase().contains(query.toLowerCase()) ||
            survey.description.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> createSurvey(SurveyModel survey) async {
    try {
      final success = await _surveyService.createSurvey(survey);
      if (success) {
        await loadSurveys(isAdmin: true);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to create survey';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSurvey(SurveyModel survey) async {
    try {
      final success = await _surveyService.updateSurvey(survey);
      if (success) {
        await loadSurveys(isAdmin: true);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update survey';
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitSurveyResponse(
    String surveyId,
    String respondentId,
    String respondentName,
    List<AnswerModel> answers,
  ) async {
    try {
      final response = SurveyResponseModel(
        id: '',
        surveyId: surveyId,
        respondentId: respondentId,
        respondentName: respondentName,
        answers: answers,
        submittedAt: DateTime.now(),
      );
      final success = await _surveyService.submitResponse(surveyId, response);
      if (success) {
        await loadSurveys();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to submit response';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSurvey(String id) async {
    try {
      final success = await _surveyService.deleteSurvey(id);
      if (success) {
        await loadSurveys(isAdmin: true);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to delete survey';
      notifyListeners();
      return false;
    }
  }

  SurveyModel? getSurveyById(String id) {
    try {
      return _surveys.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}