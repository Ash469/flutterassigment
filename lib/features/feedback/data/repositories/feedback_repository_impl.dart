import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/feedback_entry_with_media.dart';
import '../../domain/entities/feedback_media.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../datasources/feedback_local_data_source.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._localDataSource);

  final FeedbackLocalDataSource _localDataSource;

  @override
  Future<String> createFeedback({
    required FeedbackEntry entry,
    required List<FeedbackMedia> media,
  }) {
    return _localDataSource.insertFeedbackWithMedia(entry: entry, media: media);
  }

  @override
  Future<List<FeedbackEntryWithMedia>> getAllForOwner(String ownerUid) {
    return _localDataSource.getAllForOwner(ownerUid);
  }

  @override
  Future<int> countForOwner(String ownerUid) {
    return _localDataSource.countForOwner(ownerUid);
  }
}
