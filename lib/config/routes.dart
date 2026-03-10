import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/survey_creation_screen.dart';
import '../screens/survey_taking_screen.dart';
import '../screens/survey_report_screen.dart';
import '../models/survey_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String surveyCreation = '/survey-creation';
  static const String surveyTaking = '/survey-taking';
  static const String surveyReport = '/survey-report';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), settings);
      case login:
        return _buildRoute(const LoginScreen(), settings);
      case register:
        return _buildRoute(const RegistrationScreen(), settings);
      case dashboard:
        return _buildRoute(const DashboardScreen(), settings);
      case surveyCreation:
        final survey = settings.arguments as SurveyModel?;
        return _buildRoute(SurveyCreationScreen(survey: survey), settings);
      case surveyTaking:
        final survey = settings.arguments as SurveyModel;
        return _buildRoute(SurveyTakingScreen(survey: survey), settings);
      case surveyReport:
        final survey = settings.arguments as SurveyModel;
        return _buildRoute(SurveyReportScreen(survey: survey), settings);
      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}