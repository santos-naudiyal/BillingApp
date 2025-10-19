abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthChecking extends AuthState {} // 👈 add this

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final dynamic user;
  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
