import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/di/injection.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/export/presentation/bloc/export_bloc.dart';
import '../features/feedback/presentation/bloc/feedback_bloc.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class FeedbackApp extends StatefulWidget {
  const FeedbackApp({super.key});

  @override
  State<FeedbackApp> createState() => _FeedbackAppState();
}

class _FeedbackAppState extends State<FeedbackApp> {
  late final AuthBloc _authBloc;
  late final FeedbackBloc _feedbackBloc;
  late final ExportBloc _exportBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>()..add(const AuthSubscriptionRequested());
    _feedbackBloc = getIt<FeedbackBloc>();
    _exportBloc = getIt<ExportBloc>();
    _router = createAppRouter(_authBloc);
  }

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    _feedbackBloc.close();
    _exportBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<FeedbackBloc>.value(value: _feedbackBloc),
        BlocProvider<ExportBloc>.value(value: _exportBloc),
      ],
      child: MaterialApp.router(
        title: 'Feedback Collector',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
