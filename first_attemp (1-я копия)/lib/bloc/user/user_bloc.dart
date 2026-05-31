import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../services/firebase_service.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final bool _testMode;

  UserBloc({bool testMode = false, UserModel? initialUser})
      : _testMode = testMode,
        super(UserLoaded(initialUser)) {
    on<InitializeUserEvent>(_onInitializeUser);
    on<SetCurrentUserEvent>(_onSetCurrentUser);
    on<SetCurrentUserByIdEvent>(_onSetCurrentUserById);
    on<LogoutUserEvent>(_onLogoutUser);
  }

  Future<void> _onInitializeUser(
    InitializeUserEvent event,
    Emitter<UserState> emit,
  ) async {
    if (_testMode || FirebaseService.testMode) {
      // В testMode пользователь задаётся извне через initialUser.
      return;
    }
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        final user = await FirebaseService.getUser(firebaseUser.uid);
        if (user != null) {
          emit(UserLoaded(user));
          return;
        }
        // Если пользователь в Firebase Auth, но нет в Firestore, создаем
        final newUser = UserModel(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'Пользователь',
          email: firebaseUser.email ?? '',
          role: UserRole.user,
        );
        await FirebaseService.usersCollection.doc(newUser.id).set(newUser.toMap()..remove('id'));
        emit(UserLoaded(newUser));
      } else {
        final users = await FirebaseService.getAllUsers();
        if (users.isNotEmpty && state is UserLoaded && (state as UserLoaded).currentUser == null) {
          emit(UserLoaded(users.first));
        }
      }
    } catch (e) {
      // В случае ошибки оставляем текущее состояние
    }
  }

  Future<void> _onSetCurrentUser(
    SetCurrentUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoaded(event.user));
  }

  Future<void> _onSetCurrentUserById(
    SetCurrentUserByIdEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      final user = await FirebaseService.getUser(event.userId);
      if (user != null) {
        emit(UserLoaded(user));
      }
    } catch (e) {
      // В случае ошибки оставляем текущее состояние
    }
  }

  Future<void> _onLogoutUser(
    LogoutUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoaded(null));
  }

  // Вспомогательные методы для удобного доступа
  UserModel? get currentUser {
    if (state is UserLoaded) {
      return (state as UserLoaded).currentUser;
    }
    return null;
  }

  bool get isAdmin {
    if (state is UserLoaded) {
      return (state as UserLoaded).isAdmin;
    }
    return false;
  }

  bool get isManager {
    if (state is UserLoaded) {
      return (state as UserLoaded).isManager;
    }
    return false;
  }
}



