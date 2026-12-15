import 'package:equatable/equatable.dart';

class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    required this.id,
    required this.ownerUid,
    required this.ownerName,
    required this.ownerEmail,
    required this.submitterName,
    required this.submitterEmail,
    required this.submitterContact,
    required this.bugIssue,
    required this.description,
    this.deviceManufacturer,
    this.deviceModel,
    this.deviceOs,
    this.deviceOsVersion,
    this.appVersion,
    required this.createdAtUtcMillis,
  });

  final String id;
  final String ownerUid;
  final String ownerName;
  final String ownerEmail;
  final String submitterName;
  final String submitterEmail;
  final String submitterContact;
  final String bugIssue;
  final String description;
  final String? deviceManufacturer;
  final String? deviceModel;
  final String? deviceOs;
  final String? deviceOsVersion;
  final String? appVersion;
  final int createdAtUtcMillis;

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        ownerName,
        ownerEmail,
        submitterName,
        submitterEmail,
        submitterContact,
        bugIssue,
        description,
        deviceManufacturer,
        deviceModel,
        deviceOs,
        deviceOsVersion,
        appVersion,
        createdAtUtcMillis,
      ];
}
