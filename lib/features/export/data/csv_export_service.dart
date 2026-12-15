import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/file_name_generator.dart';
import '../../feedback/data/services/downloads_storage_service.dart';
import '../../feedback/domain/entities/feedback_entry_with_media.dart';
import '../../feedback/domain/repositories/feedback_repository.dart';

class CsvExportResult {
  const CsvExportResult({
    required this.fileName,
    required this.filePath,
    required this.recordCount,
  });

  final String fileName;
  final String filePath;
  final int recordCount;
}

abstract interface class CsvExportService {
  Future<CsvExportResult?> exportForOwner(String ownerUid);
  String buildCsvContent(List<FeedbackEntryWithMedia> records);
}

class CsvExportServiceImpl implements CsvExportService {
  CsvExportServiceImpl({
    required FeedbackRepository feedbackRepository,
    required DownloadsStorageService downloadsStorageService,
  })  : _feedbackRepository = feedbackRepository,
        _downloadsStorageService = downloadsStorageService;

  final FeedbackRepository _feedbackRepository;
  final DownloadsStorageService _downloadsStorageService;

  static const List<String> headers = [
    'device_owner_name',
    'device_owner_email',
    'submitter_name',
    'submitter_email',
    'submitter_contact',
    'bug_issue',
    'device_manufacturer',
    'device_model',
    'device_os',
    'app_version',
    'description',
    'media_links',
    'created_at',
    'feedback_id',
  ];

  @override
  Future<CsvExportResult?> exportForOwner(String ownerUid) async {
    final records = await _feedbackRepository.getAllForOwner(ownerUid);
    if (records.isEmpty) {
      return null;
    }

    final csvContent = buildCsvContent(records);
    final fileName = FileNameGenerator.csvExportFileName();
    final filePath = await _downloadsStorageService.writeCsvToDownloads(
      fileName: fileName,
      csvContent: csvContent,
    );

    return CsvExportResult(
      fileName: fileName,
      filePath: filePath,
      recordCount: records.length,
    );
  }

  @override
  String buildCsvContent(List<FeedbackEntryWithMedia> records) {
    final rows = <List<dynamic>>[headers];

    for (final item in records) {
      final entry = item.entry;
      final mediaLinks = item.media.map((m) => m.storedPathOrUri).join(';');
      final deviceOsCombined = [
        if (entry.deviceOs != null && entry.deviceOs!.isNotEmpty)
          entry.deviceOs!,
        if (entry.deviceOsVersion != null && entry.deviceOsVersion!.isNotEmpty)
          entry.deviceOsVersion!,
      ].join(' ');
      final createdAtIso = DateFormat('yyyy-MM-ddTHH:mm:ss\'Z\'').format(
        DateTime.fromMillisecondsSinceEpoch(
          entry.createdAtUtcMillis,
          isUtc: true,
        ),
      );

      rows.add([
        entry.ownerName,
        entry.ownerEmail,
        entry.submitterName,
        entry.submitterEmail,
        entry.submitterContact,
        entry.bugIssue,
        entry.deviceManufacturer ?? '',
        entry.deviceModel ?? '',
        deviceOsCombined,
        entry.appVersion ?? '',
        entry.description,
        mediaLinks,
        createdAtIso,
        entry.id,
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }
}
