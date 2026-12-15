import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../widgets/step_progress_bar.dart';

class BugDescriptionPage extends StatefulWidget {
  const BugDescriptionPage({super.key});

  @override
  State<BugDescriptionPage> createState() => _BugDescriptionPageState();
}

class _BugDescriptionPageState extends State<BugDescriptionPage> {
  static const int _maxLength = 5000;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initial = context.read<FeedbackBloc>().state.draft.description;
    _controller = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = Validators.validateDescription(
      _controller.text,
      maxLength: _maxLength,
    );
    final isValid = error == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bug Description'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepProgressBar(
                currentStep: 2,
                label: 'Issue Details',
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Describe the issue',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Include what happened, expected behavior, and steps to reproduce.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  expands: true,
                  maxLength: _maxLength,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    hintText: 'Write a detailed bug or issue description...',
                    alignLabelWithHint: true,
                  ),
                  onChanged: (value) {
                    context.read<FeedbackBloc>().add(DescriptionChanged(value));
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isValid
                          ? () => context.push('/media-collection')
                          : null,
                      child: const Text('Next: Media'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
