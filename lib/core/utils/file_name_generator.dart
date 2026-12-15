import 'package:intl/intl.dart';

abstract final class FileNameGenerator {
  static String csvExportFileName([DateTime? now]) {
    final timestamp =
        DateFormat('yyyyMMdd_HHmmss').format(now ?? DateTime.now());
    return 'feedback_export_$timestamp.csv';
  }

  static String mediaFileName({
    required String feedbackId,
    required String originalName,
    DateTime? now,
  }) {
    final timestamp =
        DateFormat('yyyyMMdd_HHmmss_SSS').format(now ?? DateTime.now());
    final sanitized = originalName
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final shortId =
        feedbackId.length >= 8 ? feedbackId.substring(0, 8) : feedbackId;
    return '${shortId}_${timestamp}_$sanitized';
  }
}
