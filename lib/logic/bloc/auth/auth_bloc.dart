import 'package:billingapp/data/repositries/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
  emit(AuthChecking()); // 👈 use new state
  final user = await _authRepository.getUser().first;
  if (user != null) {
    emit(AuthAuthenticated(user));
  } else {
    emit(AuthUnauthenticated());
  }
}

Future<void> _onLoginRequested(
    AuthLoginRequested event, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    await _authRepository.login(event.email, event.password);
    final user = await _authRepository.getUser().first;

    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit( AuthError('Login failed. No user found.'));
      emit(AuthUnauthenticated()); // fallback
    }
  } catch (e) {
    emit(AuthError(e.toString()));
    emit(AuthUnauthenticated()); // ensures loader stops
  }
}


 Future<void> _onRegisterRequested(
    AuthRegisterRequested event, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    await _authRepository.register(
      event.email,
      event.password,
      event.businessName,
    );
    final user = await _authRepository.getUser().first;

    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit( AuthError('Registration failed. No user found.'));
      emit(AuthUnauthenticated());
    }
  } catch (e) {
    emit(AuthError(e.toString()));
    emit(AuthUnauthenticated());
  }
}


  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _authRepository.logout();
    emit(AuthUnauthenticated());
  }
}

class AuthEvent {}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  AuthLoginRequested(this.email, this.password);
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String businessName;
  AuthRegisterRequested(this.email, this.password, this.businessName);
}

class AuthLogoutRequested extends AuthEvent {}