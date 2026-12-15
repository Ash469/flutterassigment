import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user_feedback/features/export/data/csv_export_service.dart';
import 'package:flutter_user_feedback/features/export/data/local_auth_service.dart';
import 'package:flutter_user_feedback/features/export/presentation/bloc/export_bloc.dart';
import 'package:flutter_user_feedback/features/export/presentation/bloc/export_event.dart';
import 'package:flutter_user_feedback/features/export/presentation/bloc/export_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalAuthService extends Mock implements LocalAuthService {}

class _MockCsvExportService extends Mock implements CsvExportService {}

void main() {
  late _MockLocalAuthService localAuthService;
  late _MockCsvExportService csvExportService;

  setUp(() {
    localAuthService = _MockLocalAuthService();
    csvExportService = _MockCsvExportService();
  });

  blocTest<ExportBloc, ExportState>(
    'emits ExportAuthenticationCancelled when local auth is cancelled',
    build: () {
      when(() => localAuthService.authenticateOwner())
          .thenAnswer((_) async => LocalAuthOutcome.cancelledOrFailed);
      return ExportBloc(
        localAuthService: localAuthService,
        csvExportService: csvExportService,
      );
    },
    act: (bloc) => bloc.add(const ExportRequested('owner-1')),
    expect: () => [
      const ExportAuthenticating(),
      const ExportAuthenticationCancelled(),
    ],
    verify: (_) {
      verifyNever(() => csvExportService.exportForOwner(any()));
    },
  );

  blocTest<ExportBloc, ExportState>(
    'emits ExportSuccess when local auth succeeds and records exist',
    build: () {
      when(() => localAuthService.authenticateOwner())
          .thenAnswer((_) async => LocalAuthOutcome.authenticated);
      when(() => csvExportService.exportForOwner('owner-1')).thenAnswer(
        (_) async => const CsvExportResult(
          fileName: 'feedback_export_20261215_120000.csv',
          filePath: '/downloads/feedback_export_20261215_120000.csv',
          recordCount: 2,
        ),
      );
      return ExportBloc(
        localAuthService: localAuthService,
        csvExportService: csvExportService,
      );
    },
    act: (bloc) => bloc.add(const ExportRequested('owner-1')),
    expect: () => [
      const ExportAuthenticating(),
      const ExportGenerating(),
      const ExportSuccess(
        fileName: 'feedback_export_20261215_120000.csv',
        location: '/downloads/feedback_export_20261215_120000.csv',
        recordCount: 2,
      ),
    ],
  );
}
