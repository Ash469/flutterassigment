import 'package:equatable/equatable.dart';
import 'feedback_entry.dart';
import 'feedback_media.dart';

class FeedbackEntryWithMedia extends Equatable {
  const FeedbackEntryWithMedia({
    required this.entry,
    required this.media,
  });

  final FeedbackEntry entry;
  final List<FeedbackMedia> media;

  @override
  List<Object?> get props => [entry, media];
}
