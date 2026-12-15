import 'package:sqflite/sqflite.dart';

import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/feedback_entry_with_media.dart';
import '../../domain/entities/feedback_media.dart';
import '../database/app_database.dart';

abstract interface class FeedbackLocalDataSource {
  Future<String> insertFeedbackWithMedia({
    required FeedbackEntry entry,
    required List<FeedbackMedia> media,
  });

  Future<List<FeedbackEntryWithMedia>> getAllForOwner(String ownerUid);

  Future<int> countForOwner(String ownerUid);
}

class DriftFeedbackLocalDataSource implements FeedbackLocalDataSource {
  DriftFeedbackLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<String> insertFeedbackWithMedia({
    required FeedbackEntry entry,
    required List<FeedbackMedia> media,
  }) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.insert('feedback_entries', {
        'id': entry.id,
        'owner_uid': entry.ownerUid,
        'owner_name': entry.ownerName,
        'owner_email': entry.ownerEmail,
        'submitter_name': entry.submitterName,
        'submitter_email': entry.submitterEmail,
        'submitter_contact': entry.submitterContact,
        'bug_issue': entry.bugIssue,
        'description': entry.description,
        'device_manufacturer': entry.deviceManufacturer,
        'device_model': entry.deviceModel,
        'device_os': entry.deviceOs,
        'device_os_version': entry.deviceOsVersion,
        'app_version': entry.appVersion,
        'created_at': entry.createdAtUtcMillis,
      });

      for (final item in media) {
        await txn.insert('feedback_media_items', {
          'id': item.id,
          'feedback_id': item.feedbackId,
          'original_name': item.originalName,
          'stored_name': item.storedName,
          'stored_path_or_uri': item.storedPathOrUri,
          'mime_type': item.mimeType,
          'media_type': item.mediaType.name,
          'file_size_bytes': item.fileSizeBytes,
          'created_at': item.createdAtUtcMillis,
        });
      }
    });

    return entry.id;
  }

  @override
  Future<List<FeedbackEntryWithMedia>> getAllForOwner(String ownerUid) async {
    final db = await _appDatabase.database;
    final entryRows = await db.query(
      'feedback_entries',
      where: 'owner_uid = ?',
      whereArgs: [ownerUid],
      orderBy: 'created_at DESC',
    );

    if (entryRows.isEmpty) return const [];

    final entryIds = entryRows.map((e) => e['id'] as String).toList();
    final placeholders = List.filled(entryIds.length, '?').join(',');
    final mediaRows = await db.query(
      'feedback_media_items',
      where: 'feedback_id IN ($placeholders)',
      whereArgs: entryIds,
      orderBy: 'created_at ASC',
    );

    final mediaByFeedbackId = <String, List<FeedbackMedia>>{};
    for (final row in mediaRows) {
      final feedbackId = row['feedback_id'] as String;
      final list = mediaByFeedbackId.putIfAbsent(feedbackId, () => []);
      final mediaTypeStr = row['media_type'] as String;
      list.add(
        FeedbackMedia(
          id: row['id'] as String,
          feedbackId: feedbackId,
          originalName: row['original_name'] as String,
          storedName: row['stored_name'] as String,
          storedPathOrUri: row['stored_path_or_uri'] as String,
          mimeType: row['mime_type'] as String?,
          mediaType: mediaTypeStr == FeedbackMediaType.video.name
              ? FeedbackMediaType.video
              : FeedbackMediaType.image,
          fileSizeBytes: row['file_size_bytes'] as int,
          createdAtUtcMillis: row['created_at'] as int,
        ),
      );
    }

    return entryRows
        .map(
          (row) => FeedbackEntryWithMedia(
            entry: FeedbackEntry(
              id: row['id'] as String,
              ownerUid: row['owner_uid'] as String,
              ownerName: row['owner_name'] as String,
              ownerEmail: row['owner_email'] as String,
              submitterName: row['submitter_name'] as String,
              submitterEmail: row['submitter_email'] as String,
              submitterContact: row['submitter_contact'] as String,
              bugIssue: row['bug_issue'] as String,
              description: row['description'] as String,
              deviceManufacturer: row['device_manufacturer'] as String?,
              deviceModel: row['device_model'] as String?,
              deviceOs: row['device_os'] as String?,
              deviceOsVersion: row['device_os_version'] as String?,
              appVersion: row['app_version'] as String?,
              createdAtUtcMillis: row['created_at'] as int,
            ),
            media: List.unmodifiable(
              mediaByFeedbackId[row['id'] as String] ??
                  const <FeedbackMedia>[],
            ),
          ),
        )
        .toList();
  }

  @override
  Future<int> countForOwner(String ownerUid) async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM feedback_entries WHERE owner_uid = ?',
      [ownerUid],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
