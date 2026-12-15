import '../entities/feedback_entry.dart';
import '../entities/feedback_entry_with_media.dart';
import '../entities/feedback_media.dart';

abstract interface class FeedbackRepository {
  Future<String> createFeedback({
    required FeedbackEntry entry,
    required List<FeedbackMedia> media,
  });

  Future<List<FeedbackEntryWithMedia>> getAllForOwner(String ownerUid);

  Future<int> countForOwner(String ownerUid);
}
