import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../config/theme.dart';
import '../models/survey_model.dart';
import '../models/question_model.dart';
import '../providers/auth_provider.dart';
import '../providers/survey_provider.dart' hide SurveyStatus;
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/question_widget.dart';
import '../widgets/loading_widget.dart';

class SurveyCreationScreen extends StatefulWidget {
  final SurveyModel? survey;

  const SurveyCreationScreen({super.key, this.survey});

  @override
  State<SurveyCreationScreen> createState() => _SurveyCreationScreenState();
}

class _SurveyCreationScreenState extends State<SurveyCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<QuestionModel> _questions = [];
  final Uuid _uuid = const Uuid();
  bool _isLoading = false;

  bool get isEditing => widget.survey != null;

  @override
  void initState() {
    super.initState();
    if (widget.survey != null) {
      _titleController.text = widget.survey!.title;
      _descriptionController.text = widget.survey!.description;
      _questions.addAll(widget.survey!.questions);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addQuestion() {
    setState(() {
      _questions.add(
        QuestionModel(
          id: _uuid.v4(),
          text: '',
          type: QuestionType.text,
        ),
      );
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  void _updateQuestion(int index, QuestionModel question) {
    setState(() {
      _questions[index] = question;
    });
  }

  Future<void> _saveSurvey() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one question'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final emptyQuestions = _questions.where((q) => q.text.isEmpty).toList();
    if (emptyQuestions.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all question texts'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = context.read<AuthProvider>();
    final surveyProvider = context.read<SurveyProvider>();

    final survey = SurveyModel(
      id: widget.survey?.id ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      questions: _questions,
      createdBy: authProvider.user?.email ?? '',
      createdAt: widget.survey?.createdAt ?? DateTime.now(),
      status: SurveyStatus.active,
      responses: widget.survey?.responses ?? [],
    );

    bool success;
    if (isEditing) {
      success = await surveyProvider.updateSurvey(survey);
    } else {
      success = await surveyProvider.createSurvey(survey);
    }

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Survey updated successfully'
                : 'Survey created successfully',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Survey' : 'Create Survey'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _titleController,
                    label: 'Survey Title',
                    hint: 'Enter survey title',
                    prefixIcon: Icons.title,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Enter survey description',
                    prefixIcon: Icons.description,
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Description is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Questions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton.icon(
                        onPressed: _addQuestion,
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('Add Question'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_questions.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.dividerColor,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.help_outline,
                            size: 48,
                            color: AppTheme.textSecondary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No questions added yet',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _addQuestion,
                            child: const Text('Add your first question'),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _questions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        return QuestionWidget(
                          index: index,
                          question: _questions[index],
                          onUpdate: (question) =>
                              _updateQuestion(index, question),
                          onRemove: () => _removeQuestion(index),
                        );
                      },
                    ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: CustomButton(
                          text: isEditing ? 'Update Survey' : 'Save Survey',
                          onPressed: _saveSurvey,
                          isLoading: _isLoading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          if (_isLoading) const LoadingWidget(),
        ],
      ),
    );
  }
}