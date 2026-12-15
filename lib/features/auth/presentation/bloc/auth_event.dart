import 'package:equatable/equatable.dart';
import '../../domain/app_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

final class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);

  final AppUser? user;

  @override
  List<Object?> get props => [user];
}
