import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class UserService extends ChangeNotifier {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isManager => _currentUser?.isManager ?? false;


  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> setCurrentUserById(String userId) async {
    final user = await FirebaseService.getUser(userId);
    if (user != null) {
      setCurrentUser(user);
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Future<void> initialize() async {
    final users = await FirebaseService.getAllUsers();
    if (users.isNotEmpty && _currentUser == null) {
      setCurrentUser(users.first);
    }
  }
}


