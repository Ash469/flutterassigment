import 'package:equatable/equatable.dart';
import 'feedback_media.dart';

class DraftMediaItem extends Equatable {
  const DraftMediaItem({
    required this.id,
    required this.sourcePath,
    required this.originalName,
    required this.mediaType,
    required this.fileSizeBytes,
    this.mimeType,
  });

  final String id;
  final String sourcePath;
  final String originalName;
  final FeedbackMediaType mediaType;
  final int fileSizeBytes;
  final String? mimeType;

  @override
  List<Object?> get props => [
        id,
        sourcePath,
        originalName,
        mediaType,
        fileSizeBytes,
        mimeType,
      ];
}

class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    this.submitterName = '',
    this.submitterEmail = '',
    this.submitterContact = '',
    this.bugIssue = 'Bug/Issue',
    this.description = '',
    this.media = const [],
  });

  final String submitterName;
  final String submitterEmail;
  final String submitterContact;
  final String bugIssue;
  final String description;
  final List<DraftMediaItem> media;

  int get totalMediaBytes =>
      media.fold<int>(0, (sum, item) => sum + item.fileSizeBytes);

  FeedbackDraft copyWith({
    String? submitterName,
    String? submitterEmail,
    String? submitterContact,
    String? bugIssue,
    String? description,
    List<DraftMediaItem>? media,
  }) {
    return FeedbackDraft(
      submitterName: submitterName ?? this.submitterName,
      submitterEmail: submitterEmail ?? this.submitterEmail,
      submitterContact: submitterContact ?? this.submitterContact,
      bugIssue: bugIssue ?? this.bugIssue,
      description: description ?? this.description,
      media: media ?? this.media,
    );
  }

  @override
  List<Object?> get props => [
        submitterName,
        submitterEmail,
        submitterContact,
        bugIssue,
        description,
        media,
      ];
}
