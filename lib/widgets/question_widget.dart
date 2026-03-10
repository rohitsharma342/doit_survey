import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/question_model.dart';

class QuestionWidget extends StatefulWidget {
  final int index;
  final QuestionModel question;
  final Function(QuestionModel) onUpdate;
  final VoidCallback onRemove;

  const QuestionWidget({
    super.key,
    required this.index,
    required this.question,
    required this.onUpdate,
    required this.onRemove,
  });

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  late TextEditingController _questionController;
  late List<TextEditingController> _optionControllers;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(text: widget.question.text);
    _optionControllers = (widget.question.options ?? [])
        .map((o) => TextEditingController(text: o))
        .toList();
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateQuestion() {
    final options = widget.question.type == QuestionType.multipleChoice
        ? _optionControllers.map((c) => c.text).toList()
        : null;

    widget.onUpdate(
      widget.question.copyWith(
        text: _questionController.text,
        options: options,
      ),
    );
  }

  void _changeQuestionType(QuestionType type) {
    if (type == QuestionType.multipleChoice && _optionControllers.isEmpty) {
      _optionControllers = [
        TextEditingController(text: 'Option 1'),
        TextEditingController(text: 'Option 2'),
      ];
    }

    widget.onUpdate(
      widget.question.copyWith(
        type: type,
        options: type == QuestionType.multipleChoice
            ? _optionControllers.map((c) => c.text).toList()
            : null,
      ),
    );
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(
        TextEditingController(text: 'Option ${_optionControllers.length + 1}'),
      );
    });
    _updateQuestion();
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() {
        _optionControllers[index].dispose();
        _optionControllers.removeAt(index);
      });
      _updateQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Question ${widget.index + 1}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.errorColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _questionController,
              onChanged: (_) => _updateQuestion(),
              decoration: const InputDecoration(
                hintText: 'Enter your question',
                labelText: 'Question Text',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Question Type:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SegmentedButton<QuestionType>(
                    segments: const [
                      ButtonSegment(
                        value: QuestionType.text,
                        label: Text('Text'),
                        icon: Icon(Icons.short_text, size: 18),
                      ),
                      ButtonSegment(
                        value: QuestionType.multipleChoice,
                        label: Text('Choice'),
                        icon: Icon(Icons.radio_button_checked, size: 18),
                      ),
                    ],
                    selected: {widget.question.type},
                    onSelectionChanged: (selected) {
                      _changeQuestionType(selected.first);
                    },
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.question.type == QuestionType.multipleChoice) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Options',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  TextButton.icon(
                    onPressed: _addOption,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Option'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _optionControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Radio(
                          value: index,
                          groupValue: -1,
                          onChanged: null,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _optionControllers[index],
                            onChanged: (_) => _updateQuestion(),
                            decoration: InputDecoration(
                              hintText: 'Option ${index + 1}',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        if (_optionControllers.length > 2)
                          IconButton(
                            onPressed: () => _removeOption(index),
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: AppTheme.errorColor,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}