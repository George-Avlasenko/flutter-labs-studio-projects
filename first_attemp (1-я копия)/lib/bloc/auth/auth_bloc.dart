import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../services/auth_service.dart';
import '../../services/analytics_service.dart';
import '../../services/user_status_service.dart';
import '../../services/remote_config_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthResetPasswordRequested>(_onResetPasswordRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignInRequested);

    // Слушаем изменения состояния аутентификации
    AuthService.authStateChanges.listen((user) {
      if (user != null) {
        add(const AuthCheckRequested());
      } else {
        add(const AuthCheckRequested()); // Используем событие вместо прямого emit
      }
    });

    // Проверяем текущего пользователя
    add(const AuthCheckRequested());
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = AuthService.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final credential = await AuthService.signUpWithEmailPassword(
        email: event.email,
        password: event.password,
        name: event.name,
      );
      await AnalyticsService.logSignUp('email');
      await UserStatusService.setOnline(credential.user!.uid);
      // Обновляем Remote Config после регистрации
      try {
        await RemoteConfigService().fetchAndActivate();
        debugPrint('✅ Remote Config обновлен после регистрации');
      } catch (e) {
        debugPrint('⚠️ Ошибка обновления Remote Config после регистрации: $e');
      }
      emit(AuthAuthenticated(credential.user!));
    } catch (e) {
      final errorString = e.toString();
      String userFriendlyMessage = errorString;
      
      // Обработка специфичных ошибок аутентификации
      if (errorString.contains('CONFIGURATION_NOT_FOUND') ||
          errorString.contains('RecaptchaAction')) {
        userFriendlyMessage = '''❌ Ошибка конфигурации Firebase Authentication!
''';
      } else if (errorString.contains('email-already-in-use') ||
                 errorString.contains('EMAIL_EXISTS')) {
        userFriendlyMessage = 'Этот email уже зарегистрирован. Используйте другой email или войдите.';
      } else if (errorString.contains('weak-password') ||
                 errorString.contains('WEAK_PASSWORD')) {
        userFriendlyMessage = 'Пароль слишком слабый. Используйте минимум 6 символов.';
      } else if (errorString.contains('invalid-email') ||
                 errorString.contains('INVALID_EMAIL')) {
        userFriendlyMessage = 'Некорректный email адрес. Проверьте правильность ввода.';
      }
      
      emit(AuthError(userFriendlyMessage));
    }
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final credential = await AuthService.signInWithEmailPassword(
        email: event.email,
        password: event.password,
      );
      await AnalyticsService.logLogin('email');
      await UserStatusService.setOnline(credential.user!.uid);
      // Обновляем Remote Config после входа
      try {
        await RemoteConfigService().fetchAndActivate();
        debugPrint('✅ Remote Config обновлен после входа');
      } catch (e) {
        debugPrint('⚠️ Ошибка обновления Remote Config после входа: $e');
      }
      emit(AuthAuthenticated(credential.user!));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = AuthService.currentUser;
      if (user != null) {
        await UserStatusService.setOffline(user.uid);
      }
      await AuthService.signOut();
      // Обновляем Remote Config после выхода
      try {
        await RemoteConfigService().fetchAndActivate();
        debugPrint('✅ Remote Config обновлен после выхода');
      } catch (e) {
        debugPrint('⚠️ Ошибка обновления Remote Config после выхода: $e');
      }
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onResetPasswordRequested(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await AuthService.resetPassword(event.email);
      emit(const AuthPasswordResetSent());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final credential = await AuthService.signInWithGoogle();
      await AnalyticsService.logLogin('google');
      await UserStatusService.setOnline(credential.user!.uid);
      // Обновляем Remote Config после входа через Google
      try {
        await RemoteConfigService().fetchAndActivate();
        debugPrint('✅ Remote Config обновлен после входа через Google');
      } catch (e) {
        debugPrint('⚠️ Ошибка обновления Remote Config после входа через Google: $e');
      }
      emit(AuthAuthenticated(credential.user!));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}

