import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserStatusService {
  static final DatabaseReference _database = FirebaseDatabase.instance.ref();
  static DatabaseReference? _userStatusRef;
  static DatabaseReference? _lastSeenRef;


  static Future<void> setOnline(String userId) async {
    _userStatusRef = _database.child('users/$userId/status');
    _lastSeenRef = _database.child('users/$userId/lastSeen');

    await _userStatusRef!.set('online');
    await _lastSeenRef!.set(DateTime.now().toIso8601String());

    _userStatusRef!.onDisconnect().set('offline');
    _lastSeenRef!.onDisconnect().set(DateTime.now().toIso8601String());
  }

  static Future<void> setOffline(String userId) async {
    final statusRef = _database.child('users/$userId/status');
    final lastSeenRef = _database.child('users/$userId/lastSeen');

    await statusRef.set('offline');
    await lastSeenRef.set(DateTime.now().toIso8601String());
  }

  // Получить статус пользователя (Stream)
  static Stream<Map<String, dynamic>?> getUserStatusStream(String userId) {
    final userRef = _database.child('users/$userId');
    return userRef.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;

      return {
        'status': data['status'] as String? ?? 'offline',
        'lastSeen': data['lastSeen'] as String?,
      };
    });
  }

  // Получить статус пользователя (однократно)
  static Future<Map<String, dynamic>?> getUserStatus(String userId) async {
    final snapshot = await _database.child('users/$userId').get();
    if (!snapshot.exists) return null;

    final data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return null;

    return {
      'status': data['status'] as String? ?? 'offline',
      'lastSeen': data['lastSeen'] as String?,
    };
  }
}

