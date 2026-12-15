import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/auth/data/auth_remote_data_source.dart';
import '../../features/auth/data/auth_repository_impl.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/export/data/csv_export_service.dart';
import '../../features/export/data/local_auth_service.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/data/database/app_database.dart';
import '../../features/feedback/data/datasources/feedback_local_data_source.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/data/services/device_metadata_service.dart';
import '../../features/feedback/data/services/downloads_storage_service.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/domain/usecases/submit_feedback.dart';
import '../../features/feedback/presentation/bloc/feedback_bloc.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  if (getIt.isRegistered<AppDatabase>()) return;

  // Database
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Auth
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => FirebaseAuthRemoteDataSource(
      firebaseAuth: FirebaseAuth.instance,
      googleSignIn: GoogleSignIn(),
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
  );
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: getIt<AuthRepository>()),
  );

  // Feedback data & services
  getIt.registerLazySingleton<FeedbackLocalDataSource>(
    () => DriftFeedbackLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(getIt<FeedbackLocalDataSource>()),
  );
  getIt.registerLazySingleton<DownloadsStorageService>(
    () => DownloadsStorageServiceImpl(),
  );
  getIt.registerLazySingleton<DeviceMetadataService>(
    () => DeviceMetadataServiceImpl(),
  );
  getIt.registerLazySingleton<SubmitFeedbackUseCase>(
    () => SubmitFeedbackUseCase(
      repository: getIt<FeedbackRepository>(),
      downloadsStorageService: getIt<DownloadsStorageService>(),
      deviceMetadataService: getIt<DeviceMetadataService>(),
    ),
  );
  getIt.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(
      submitFeedbackUseCase: getIt<SubmitFeedbackUseCase>(),
    ),
  );

  // Export
  getIt.registerLazySingleton<LocalAuthService>(
    () => LocalAuthServiceImpl(),
  );
  getIt.registerLazySingleton<CsvExportService>(
    () => CsvExportServiceImpl(
      feedbackRepository: getIt<FeedbackRepository>(),
      downloadsStorageService: getIt<DownloadsStorageService>(),
    ),
  );
  getIt.registerFactory<ExportBloc>(
    () => ExportBloc(
      localAuthService: getIt<LocalAuthService>(),
      csvExportService: getIt<CsvExportService>(),
    ),
  );
}
