import 'package:equatable/equatable.dart';

enum FeedbackMediaType {
  image,
  video,
}

class FeedbackMedia extends Equatable {
  const FeedbackMedia({
    required this.id,
    required this.feedbackId,
    required this.originalName,
    required this.storedName,
    required this.storedPathOrUri,
    this.mimeType,
    required this.mediaType,
    required this.fileSizeBytes,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String feedbackId;
  final String originalName;
  final String storedName;
  final String storedPathOrUri;
  final String? mimeType;
  final FeedbackMediaType mediaType;
  final int fileSizeBytes;
  final int createdAtUtcMillis;

  @override
  List<Object?> get props => [
        id,
        feedbackId,
        originalName,
        storedName,
        storedPathOrUri,
        mimeType,
        mediaType,
        fileSizeBytes,
        createdAtUtcMillis,
      ];
}
