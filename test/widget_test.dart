import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user_feedback/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_user_feedback/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_user_feedback/features/auth/presentation/pages/login_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  testWidgets('LoginPage renders Google Sign-In button', (tester) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(const Unauthenticated());
    when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const LoginPage(),
        ),
      ),
    );

    expect(find.text('Feedback Collector'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
