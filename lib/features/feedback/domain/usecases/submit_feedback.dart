import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/app_user.dart';
import '../../data/services/device_metadata_service.dart';
import '../../data/services/downloads_storage_service.dart';
import '../entities/feedback_draft.dart';
import '../entities/feedback_entry.dart';
import '../entities/feedback_media.dart';
import '../repositories/feedback_repository.dart';

class SubmitFeedbackUseCase {
  SubmitFeedbackUseCase({
    required FeedbackRepository repository,
    required DownloadsStorageService downloadsStorageService,
    required DeviceMetadataService deviceMetadataService,
    Uuid? uuid,
  })  : _repository = repository,
        _downloadsStorageService = downloadsStorageService,
        _deviceMetadataService = deviceMetadataService,
        _uuid = uuid ?? const Uuid();

  final FeedbackRepository _repository;
  final DownloadsStorageService _downloadsStorageService;
  final DeviceMetadataService _deviceMetadataService;
  final Uuid _uuid;

  Future<String> call({
    required AppUser owner,
    required FeedbackDraft draft,
  }) async {
    final feedbackId = _uuid.v4();
    final nowMillis = DateTime.now().toUtc().millisecondsSinceEpoch;
    final metadata = await _deviceMetadataService.capture();

    final copiedPaths = <String>[];
    final mediaEntities = <FeedbackMedia>[];

    try {
      for (final item in draft.media) {
        final storedPath = await _downloadsStorageService.copyMediaToDownloads(
          sourcePath: item.sourcePath,
          feedbackId: feedbackId,
          originalName: item.originalName,
        );
        copiedPaths.add(storedPath);

        mediaEntities.add(
          FeedbackMedia(
            id: _uuid.v4(),
            feedbackId: feedbackId,
            originalName: item.originalName,
            storedName: p.basename(storedPath),
            storedPathOrUri: storedPath,
            mimeType: item.mimeType,
            mediaType: item.mediaType,
            fileSizeBytes: item.fileSizeBytes,
            createdAtUtcMillis: nowMillis,
          ),
        );
      }

      final entry = FeedbackEntry(
        id: feedbackId,
        ownerUid: owner.uid,
        ownerName: owner.displayName,
        ownerEmail: owner.email,
        submitterName: draft.submitterName.trim(),
        submitterEmail: draft.submitterEmail.trim(),
        submitterContact: draft.submitterContact.trim(),
        bugIssue:
            draft.bugIssue.trim().isEmpty ? 'Bug/Issue' : draft.bugIssue.trim(),
        description: draft.description.trim(),
        deviceManufacturer: metadata.manufacturer,
        deviceModel: metadata.model,
        deviceOs: metadata.os,
        deviceOsVersion: metadata.osVersion,
        appVersion: metadata.appVersion,
        createdAtUtcMillis: nowMillis,
      );

      return await _repository.createFeedback(
        entry: entry,
        media: mediaEntities,
      );
    } catch (e) {
      await _downloadsStorageService.deleteFilesIfExist(copiedPaths);
      if (e is AppException) rethrow;
      throw AppException(
        'Failed to save feedback locally. Please try again.',
        code: 'submit_failed',
        cause: e,
      );
    }
  }
}
