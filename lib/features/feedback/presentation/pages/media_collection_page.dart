import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/feedback_draft.dart';
import '../../domain/entities/feedback_media.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import '../widgets/step_progress_bar.dart';

class MediaCollectionPage extends StatefulWidget {
  const MediaCollectionPage({super.key});

  @override
  State<MediaCollectionPage> createState() => _MediaCollectionPageState();
}

class _MediaCollectionPageState extends State<MediaCollectionPage> {
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  Future<void> _pickImages() async {
    try {
      final files = await _picker.pickMultiImage();
      if (files.isEmpty || !mounted) return;
      await _addPickedFiles(files, FeedbackMediaType.image);
    } catch (e) {
      _showSnack('Unable to pick images. Check gallery permissions.');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      await _addPickedFiles([file], FeedbackMediaType.video);
    } catch (e) {
      _showSnack('Unable to pick video. Check gallery permissions.');
    }
  }

  Future<void> _capturePhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.camera);
      if (file == null || !mounted) return;
      await _addPickedFiles([file], FeedbackMediaType.image);
    } catch (e) {
      _showSnack('Unable to open camera. Check camera permissions.');
    }
  }

  Future<void> _addPickedFiles(
    List<XFile> files,
    FeedbackMediaType type,
  ) async {
    final items = <DraftMediaItem>[];
    for (final file in files) {
      final ioFile = File(file.path);
      if (!await ioFile.exists()) continue;
      final size = await ioFile.length();
      items.add(
        DraftMediaItem(
          id: _uuid.v4(),
          sourcePath: file.path,
          originalName: p.basename(file.path),
          mediaType: type,
          fileSizeBytes: size,
          mimeType: file.mimeType,
        ),
      );
    }
    if (items.isNotEmpty && mounted) {
      context.read<FeedbackBloc>().add(MediaAdded(items));
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listener: (context, state) {
        if (state.status == FeedbackSubmissionStatus.success) {
          context.go('/thank-you');
        } else if (state.errorMessage != null &&
            state.status != FeedbackSubmissionStatus.submitting) {
          _showSnack(state.errorMessage!);
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.status == FeedbackSubmissionStatus.submitting;
        final draft = state.draft;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Media Collection'),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgressBar(
                    currentStep: 3,
                    label: 'Attachments & Review',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Attach images or videos (optional)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Limits: up to 10 attachments, 25 MB per video, 100 MB total.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ActionChip(
                        avatar:
                            const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Images'),
                        onPressed: isSubmitting ? null : _pickImages,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.videocam_outlined, size: 18),
                        label: const Text('Video'),
                        onPressed: isSubmitting ? null : _pickVideo,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Camera'),
                        onPressed: isSubmitting ? null : _capturePhoto,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: draft.media.isEmpty
                        ? Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Center(
                              child: Text(
                                'No media attached.\nYou can submit without attachments.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: draft.media.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final item = draft.media[index];
                              return Card(
                                child: ListTile(
                                  leading:
                                      item.mediaType == FeedbackMediaType.image
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Image.file(
                                                File(item.sourcePath),
                                                width: 48,
                                                height: 48,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.broken_image_outlined,
                                                ),
                                              ),
                                            )
                                          : const CircleAvatar(
                                              backgroundColor:
                                                  AppColors.primaryLight,
                                              child: Icon(
                                                Icons.videocam_rounded,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                  title: Text(
                                    item.originalName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${item.mediaType.name.toUpperCase()} • ${_formatBytes(item.fileSizeBytes)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: isSubmitting
                                        ? null
                                        : () => context
                                            .read<FeedbackBloc>()
                                            .add(MediaRemoved(item.id)),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Summary',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${draft.submitterName.trim()} (${draft.submitterEmail.trim()})',
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          'Attachments: ${draft.media.length} (${_formatBytes(draft.totalMediaBytes)})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isSubmitting ? null : () => context.pop(),
                          child: const Text('Back'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () {
                                  final authState =
                                      context.read<AuthBloc>().state;
                                  if (authState is Authenticated) {
                                    context.read<FeedbackBloc>().add(
                                          SubmitFeedbackRequested(
                                            authState.user,
                                          ),
                                        );
                                  }
                                },
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Submit'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
