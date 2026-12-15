import 'package:equatable/equatable.dart';

sealed class ExportState extends Equatable {
  const ExportState();

  @override
  List<Object?> get props => [];
}

final class ExportIdle extends ExportState {
  const ExportIdle();
}

final class ExportAuthenticating extends ExportState {
  const ExportAuthenticating();
}

final class ExportGenerating extends ExportState {
  const ExportGenerating();
}

final class ExportSuccess extends ExportState {
  const ExportSuccess({
    required this.fileName,
    required this.location,
    required this.recordCount,
  });

  final String fileName;
  final String location;
  final int recordCount;

  @override
  List<Object?> get props => [fileName, location, recordCount];
}

final class ExportEmpty extends ExportState {
  const ExportEmpty();
}

final class ExportAuthenticationCancelled extends ExportState {
  const ExportAuthenticationCancelled();
}

final class ExportFailure extends ExportState {
  const ExportFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
