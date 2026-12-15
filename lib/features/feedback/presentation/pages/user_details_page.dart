import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../export/presentation/bloc/export_bloc.dart';
import '../../../export/presentation/bloc/export_event.dart';
import '../../../export/presentation/bloc/export_state.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import '../widgets/step_progress_bar.dart';

class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _contactController;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackBloc>().state.draft;
    _nameController = TextEditingController(text: draft.submitterName);
    _emailController = TextEditingController(text: draft.submitterEmail);
    _contactController = TextEditingController(text: draft.submitterContact);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _syncDraft() {
    context.read<FeedbackBloc>().add(
          DraftUserDetailsChanged(
            name: _nameController.text,
            email: _emailController.text,
            contact: _contactController.text,
          ),
        );
  }

  bool get _isFormValid =>
      Validators.validateName(_nameController.text) == null &&
      Validators.validateEmail(_emailController.text) == null &&
      Validators.validateContact(_contactController.text) == null;

  void _onNextPressed() {
    setState(() => _hasInteracted = true);
    if (_formKey.currentState?.validate() ?? false) {
      _syncDraft();
      context.push('/bug-description');
    }
  }

  void _onExportPressed() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ExportBloc>().add(ExportRequested(authState.user.uid));
    }
  }

  void _onSignOutPressed() {
    context.read<FeedbackBloc>().add(const FeedbackDraftReset());
    context.read<AuthBloc>().add(const SignOutRequested());
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<FeedbackBloc, FeedbackState>(
          listenWhen: (prev, curr) =>
              prev.draft.submitterName != curr.draft.submitterName &&
              curr.draft.submitterName.isEmpty,
          listener: (context, state) {
            _nameController.clear();
            _emailController.clear();
            _contactController.clear();
            setState(() => _hasInteracted = false);
          },
        ),
        BlocListener<ExportBloc, ExportState>(
          listener: (context, state) {
            if (state is ExportSuccess) {
              _showSnack(
                'Exported ${state.recordCount} record(s) to ${state.fileName}',
              );
            } else if (state is ExportEmpty) {
              _showSnack('No feedback records found for this account.');
            } else if (state is ExportAuthenticationCancelled) {
              _showSnack('Authentication cancelled. Export aborted.');
            } else if (state is ExportFailure) {
              _showSnack(state.message);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Details'),
          actions: [
            BlocBuilder<ExportBloc, ExportState>(
              builder: (context, exportState) {
                final isExporting = exportState is ExportAuthenticating ||
                    exportState is ExportGenerating;
                return IconButton(
                  tooltip: 'Export CSV',
                  onPressed: isExporting ? null : _onExportPressed,
                  icon: isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded),
                );
              },
            ),
            IconButton(
              tooltip: 'Sign out',
              onPressed: _onSignOutPressed,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _hasInteracted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const StepProgressBar(
                        currentStep: 1,
                        label: 'Submitter Info',
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Who is reporting this issue?',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Enter the submitter\'s details to begin a new feedback entry.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          hintText: 'e.g. Alex Johnson',
                        ),
                        validator: Validators.validateName,
                        onChanged: (_) {
                          _syncDraft();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _emailController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'e.g. alex@example.com',
                        ),
                        validator: Validators.validateEmail,
                        onChanged: (_) {
                          _syncDraft();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _contactController,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number',
                          hintText: 'e.g. +1 555 123 4567',
                        ),
                        validator: Validators.validateContact,
                        onChanged: (_) {
                          _syncDraft();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ElevatedButton(
                        onPressed: _isFormValid ? _onNextPressed : null,
                        child: const Text('Next: Bug Description'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
