import 'package:equatable/equatable.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

final class ExportRequested extends ExportEvent {
  const ExportRequested(this.ownerUid);

  final String ownerUid;

  @override
  List<Object?> get props => [ownerUid];
}

final class ExportReset extends ExportEvent {
  const ExportReset();
}
