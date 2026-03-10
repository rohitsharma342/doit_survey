import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/routes.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/survey_provider.dart';
import '../widgets/survey_card.dart';
import '../widgets/notification_dropdown.dart';
import '../widgets/loading_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  bool _showNotifications = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSurveys();
    });
  }

  void _loadSurveys() {
    final authProvider = context.read<AuthProvider>();
    final surveyProvider = context.read<SurveyProvider>();
    surveyProvider.loadSurveys(isAdmin: authProvider.isAdmin);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final surveyProvider = context.watch<SurveyProvider>();
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(authProvider),
                if (isAdmin) _buildSearchBar(surveyProvider),
                Expanded(
                  child: _buildSurveyList(surveyProvider, isAdmin),
                ),
              ],
            ),
            if (_showNotifications)
              Positioned(
                top: 60,
                right: 16,
                child: NotificationDropdown(
                  onClose: () {
                    setState(() {
                      _showNotifications = false;
                    });
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.surveyCreation);
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Survey'),
            )
          : null,
    );
  }

  Widget _buildHeader(AuthProvider authProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.primaryDark],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                authProvider.user?.name.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  authProvider.user?.name ?? 'User',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _showNotifications = !_showNotifications;
                  });
                },
                icon: const Icon(Icons.notifications_outlined),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_outlined),
            color: AppTheme.errorColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(SurveyProvider surveyProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        onChanged: surveyProvider.searchSurveys,
        decoration: InputDecoration(
          hintText: 'Search surveys...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    surveyProvider.searchSurveys('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildSurveyList(SurveyProvider surveyProvider, bool isAdmin) {
    if (surveyProvider.status == SurveyStatus.loading) {
      return const LoadingWidget();
    }

    if (surveyProvider.surveys.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.poll_outlined,
              size: 80,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No surveys available',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isAdmin
                  ? 'Create your first survey to get started'
                  : 'Check back later for new surveys',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadSurveys();
      },
      color: AppTheme.primaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: surveyProvider.surveys.length,
        itemBuilder: (context, index) {
          final survey = surveyProvider.surveys[index];
          return SurveyCard(
            survey: survey,
            isAdmin: isAdmin,
            onTap: () {
              if (isAdmin) {
                Navigator.pushNamed(
                  context,
                  AppRoutes.surveyReport,
                  arguments: survey,
                );
              } else {
                Navigator.pushNamed(
                  context,
                  AppRoutes.surveyTaking,
                  arguments: survey,
                );
              }
            },
            onEdit: isAdmin
                ? () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.surveyCreation,
                      arguments: survey,
                    );
                  }
                : null,
          );
        },
      ),
    );
  }
}