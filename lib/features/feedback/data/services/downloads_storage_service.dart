import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/file_name_generator.dart';

abstract interface class DownloadsStorageService {
  Future<Directory> resolveDownloadsDirectory();

  Future<String> copyMediaToDownloads({
    required String sourcePath,
    required String feedbackId,
    required String originalName,
  });

  Future<String> writeCsvToDownloads({
    required String fileName,
    required String csvContent,
  });

  Future<void> deleteFilesIfExist(List<String> paths);
}

class DownloadsStorageServiceImpl implements DownloadsStorageService {
  static const String _appFolderName = 'FlutterUserFeedback';

  @override
  Future<Directory> resolveDownloadsDirectory() async {
    Directory? baseDir;
    if (Platform.isAndroid) {
      const publicDownloads = '/storage/emulated/0/Download';
      final publicDir = Directory(publicDownloads);
      if (await publicDir.exists()) {
        baseDir = publicDir;
      } else {
        baseDir = await getDownloadsDirectory();
      }
    } else if (Platform.isIOS) {
      baseDir = await getApplicationDocumentsDirectory();
    } else {
      baseDir = await getDownloadsDirectory() ??
          await getApplicationDocumentsDirectory();
    }

    if (baseDir == null) {
      throw const AppException(
        'Unable to resolve Downloads directory on this device.',
        code: 'downloads_dir_unavailable',
      );
    }

    final targetDir = Directory(p.join(baseDir.path, _appFolderName));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    return targetDir;
  }

  @override
  Future<String> copyMediaToDownloads({
    required String sourcePath,
    required String feedbackId,
    required String originalName,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw AppException(
        'Selected media file "$originalName" is no longer available.',
        code: 'source_file_missing',
      );
    }

    final downloadsDir = await resolveDownloadsDirectory();
    final mediaDir = Directory(p.join(downloadsDir.path, 'media'));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }

    final storedName = FileNameGenerator.mediaFileName(
      feedbackId: feedbackId,
      originalName: originalName,
    );
    final destinationPath = p.join(mediaDir.path, storedName);
    await sourceFile.copy(destinationPath);
    return destinationPath;
  }

  @override
  Future<String> writeCsvToDownloads({
    required String fileName,
    required String csvContent,
  }) async {
    final downloadsDir = await resolveDownloadsDirectory();
    final exportsDir = Directory(p.join(downloadsDir.path, 'exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }

    final destinationPath = p.join(exportsDir.path, fileName);
    final file = File(destinationPath);
    await file.writeAsString(csvContent, flush: true);
    return destinationPath;
  }

  @override
  Future<void> deleteFilesIfExist(List<String> paths) async {
    for (final path in paths) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
  }
}
