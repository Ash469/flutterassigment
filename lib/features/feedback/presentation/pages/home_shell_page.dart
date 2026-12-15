import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/glass_card.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../export/presentation/bloc/export_bloc.dart';
import '../../../export/presentation/bloc/export_event.dart';
import '../../../export/presentation/bloc/export_state.dart';
import '../../domain/entities/feedback_entry_with_media.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _currentIndex = 0;
  List<FeedbackEntryWithMedia> _history = const [];
  bool _loadingHistory = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;
    setState(() => _loadingHistory = true);
    try {
      final items =
          await getIt<FeedbackRepository>().getAllForOwner(authState.user.uid);
      if (mounted) {
        setState(() {
          _history = items;
          _loadingHistory = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingHistory = false);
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
    return BlocListener<ExportBloc, ExportState>(
      listener: (context, state) {
        if (state is ExportSuccess) {
          _showSnack(
            'Exported ${state.recordCount} record(s) to ${state.location}',
          );
        } else if (state is ExportEmpty) {
          _showSnack('No feedback records found for this account.');
        } else if (state is ExportAuthenticationCancelled) {
          _showSnack('Authentication cancelled. Export aborted.');
        } else if (state is ExportFailure) {
          _showSnack(state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            switch (_currentIndex) {
              0 => 'Home',
              1 => 'Feedback History',
              _ => 'Profile',
            },
          ),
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
          ],
        ),
        body: GlassBackground(
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _buildHomeTab(context),
              _buildHistoryTab(context),
              _buildProfileTab(context),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) _loadHistory();
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final userName =
        authState is Authenticated ? authState.user.displayName : 'Owner';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, $userName',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Collect structured bug reports and media locally on this device.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () async {
                await context.push('/user-details');
                _loadHistory();
              },
              icon: const Icon(Icons.add_comment_outlined),
              label: const Text('Submit Feedback'),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _onExportPressed,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export Feedback CSV'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab(BuildContext context) {
    if (_loadingHistory) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_history.isEmpty) {
      return const Center(
        child: Text(
          'No feedback submitted yet.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadHistory,
        child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _history.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final item = _history[index];
          final entry = item.entry;
          final dateStr = DateFormat('MMM d, yyyy • HH:mm').format(
            DateTime.fromMillisecondsSinceEpoch(entry.createdAtUtcMillis),
          );
          return Card(
            child: ListTile(
              onTap: () => _openFeedbackDetail(context, item),
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  entry.submitterName.isNotEmpty
                      ? entry.submitterName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.submitterName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(
                    entry.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.media.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.attach_file_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.media.length} attachment(s)',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  void _openFeedbackDetail(
    BuildContext context,
    FeedbackEntryWithMedia item,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FeedbackDetailView(item: item),
      ),
    );
  }

  Widget _buildProfileTab(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! Authenticated) {
      return const SizedBox.shrink();
    }
    final user = authState.user;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryLight,
                    backgroundImage: user.photoUrl != null
                        ? NetworkImage(user.photoUrl!)
                        : null,
                    child: user.photoUrl == null
                        ? const Icon(
                            Icons.person_rounded,
                            size: 36,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    user.displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'UID: ${user.uid}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: _onSignOutPressed,
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackDetailView extends StatelessWidget {
  const _FeedbackDetailView({required this.item});

  final FeedbackEntryWithMedia item;

  @override
  Widget build(BuildContext context) {
    final entry = item.entry;
    final dateStr = DateFormat('MMM d, yyyy • HH:mm').format(
      DateTime.fromMillisecondsSinceEpoch(entry.createdAtUtcMillis),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Feedback Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.submitterName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.submitterEmail} • ${entry.submitterContact}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                dateStr,
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const Divider(height: AppSpacing.xl),
              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(entry.description, style: const TextStyle(height: 1.5)),
              if (item.media.isNotEmpty) ...[
                const Divider(height: AppSpacing.xl),
                Text(
                  'Attachments (${item.media.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: item.media.map((m) {
                    if (m.mediaType == FeedbackMediaType.image) {
                      return GestureDetector(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => Dialog(
                            child: InteractiveViewer(
                              child: Image.file(File(m.storedPathOrUri)),
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(m.storedPathOrUri),
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 96,
                              height: 96,
                              color: AppColors.surfaceVariant,
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                        ),
                      );
                    }
                    return ActionChip(
                      avatar: const Icon(Icons.videocam_rounded, size: 18),
                      label: Text(m.originalName),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Saved at: ${m.storedPathOrUri}'),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
