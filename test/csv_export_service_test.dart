import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user_feedback/features/export/data/csv_export_service.dart';
import 'package:flutter_user_feedback/features/feedback/data/services/downloads_storage_service.dart';
import 'package:flutter_user_feedback/features/feedback/domain/entities/feedback_entry.dart';
import 'package:flutter_user_feedback/features/feedback/domain/entities/feedback_entry_with_media.dart';
import 'package:flutter_user_feedback/features/feedback/domain/entities/feedback_media.dart';
import 'package:flutter_user_feedback/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeedbackRepository extends Mock implements FeedbackRepository {}

class _MockDownloadsStorageService extends Mock
    implements DownloadsStorageService {}

void main() {
  late CsvExportServiceImpl service;

  setUp(() {
    service = CsvExportServiceImpl(
      feedbackRepository: _MockFeedbackRepository(),
      downloadsStorageService: _MockDownloadsStorageService(),
    );
  });

  test(
      'buildCsvContent includes exact headers and escapes commas, quotes, newlines, and Unicode',
      () {
    const record = FeedbackEntryWithMedia(
      entry: FeedbackEntry(
        id: 'fb-1',
        ownerUid: 'owner-1',
        ownerName: 'Owner Name',
        ownerEmail: 'owner@example.com',
        submitterName: 'Alex, "The Tester"',
        submitterEmail: 'alex@example.com',
        submitterContact: '+1 555 0100',
        bugIssue: 'Bug/Issue',
        description: 'Line 1\nLine 2 with emoji 🚀 and comma, here',
        deviceManufacturer: 'Google',
        deviceModel: 'Pixel 8',
        deviceOs: 'Android',
        deviceOsVersion: '14',
        appVersion: '1.0.0+1',
        createdAtUtcMillis: 1700000000000,
      ),
      media: [
        FeedbackMedia(
          id: 'm-1',
          feedbackId: 'fb-1',
          originalName: 'shot1.png',
          storedName: 'fb-1_shot1.png',
          storedPathOrUri: '/downloads/shot1.png',
          mediaType: FeedbackMediaType.image,
          fileSizeBytes: 1024,
          createdAtUtcMillis: 1700000000000,
        ),
        FeedbackMedia(
          id: 'm-2',
          feedbackId: 'fb-1',
          originalName: 'clip.mp4',
          storedName: 'fb-1_clip.mp4',
          storedPathOrUri: '/downloads/clip.mp4',
          mediaType: FeedbackMediaType.video,
          fileSizeBytes: 2048,
          createdAtUtcMillis: 1700000000000,
        ),
      ],
    );

    final csv = service.buildCsvContent([record]);

    expect(csv, startsWith(CsvExportServiceImpl.headers.join(',')));
    expect(csv, contains('/downloads/shot1.png;/downloads/clip.mp4'));
    expect(csv, contains('🚀'));
    expect(csv, contains('"Alex, ""The Tester"""'));
  });
}
