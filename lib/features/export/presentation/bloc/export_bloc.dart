import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../data/csv_export_service.dart';
import '../../data/local_auth_service.dart';
import 'export_event.dart';
import 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required LocalAuthService localAuthService,
    required CsvExportService csvExportService,
  })  : _localAuthService = localAuthService,
        _csvExportService = csvExportService,
        super(const ExportIdle()) {
    on<ExportRequested>(_onExportRequested);
    on<ExportReset>((_, emit) => emit(const ExportIdle()));
  }

  final LocalAuthService _localAuthService;
  final CsvExportService _csvExportService;

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state is ExportAuthenticating || state is ExportGenerating) return;

    emit(const ExportAuthenticating());

    try {
      final outcome = await _localAuthService.authenticateOwner();
      if (outcome != LocalAuthOutcome.authenticated) {
        emit(const ExportAuthenticationCancelled());
        return;
      }

      emit(const ExportGenerating());
      final result = await _csvExportService.exportForOwner(event.ownerUid);
      if (result == null) {
        emit(const ExportEmpty());
        return;
      }

      emit(
        ExportSuccess(
          fileName: result.fileName,
          location: result.filePath,
          recordCount: result.recordCount,
        ),
      );
    } on AppException catch (e) {
      emit(ExportFailure(e.message));
    } catch (_) {
      emit(const ExportFailure('Failed to export CSV. Please try again.'));
    }
  }
}
