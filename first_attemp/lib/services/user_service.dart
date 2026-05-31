import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'hive_service.dart';

class UserService extends ChangeNotifier {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isManager => _currentUser?.isManager ?? false;

  // Установка текущего пользователя
  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  // Получение пользователя по ID
  void setCurrentUserById(String userId) {
    final user = HiveService.getUser(userId);
    if (user != null) {
      setCurrentUser(user);
    }
  }

  // Выход
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Инициализация с первым пользователем
  void initialize() {
    final users = HiveService.getAllUsers();
    if (users.isNotEmpty && _currentUser == null) {
      setCurrentUser(users.first);
    }
  }
}


