import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_state.dart';
import '../services/firebase_service.dart';
import '../services/user_status_service.dart';
import 'dart:async';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  StreamSubscription<Map<String, dynamic>?>? _statusSubscription;
  Map<String, dynamic>? _userStatus;

  @override
  void initState() {
    super.initState();
    if (FirebaseService.testMode) {
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      UserStatusService.setOnline(user.uid);
      _statusSubscription = UserStatusService.getUserStatusStream(user.uid)
          .listen((status) {
        setState(() {
          _userStatus = status;
        });
      });
    }
  }

  @override
  void dispose() {
    if (!FirebaseService.testMode) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        UserStatusService.setOffline(user.uid);
      }
    }
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FirebaseService.testMode) {
      return BlocBuilder<UserBloc, UserState>(
        builder: (context, userState) {
          final userModel = userState is UserLoaded ? userState.currentUser : null;
          if (userModel == null) {
            return const Scaffold(
              key: Key('profile_screen'),
              body: Center(child: Text('Пользователь не найден')),
            );
          }

          return Scaffold(
            key: const Key('profile_screen'),
            appBar: AppBar(
              title: const Text('Профиль'),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Имя: ${userModel.name}'),
                  const SizedBox(height: 8),
                  Text('Email: ${userModel.email}'),
                  const SizedBox(height: 8),
                  Text('Роль: ${userModel.role.name}'),
                ],
              ),
            ),
          );
        },
      );
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Пользователь не найден')),
      );
    }

    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.blue,
                child: Text(
                  user.displayName?.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(fontSize: 48, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Имя', user.displayName ?? 'Не указано'),
                    const Divider(),
                    _buildInfoRow('Email', user.email ?? 'Не указан'),
                    const Divider(),
                    _buildInfoRow(
                      'ID пользователя',
                      user.uid.substring(0, 8) + '...',
                    ),
                    const Divider(),
                    _buildInfoRow(
                      'Email подтвержден',
                      user.emailVerified ? 'Да' : 'Нет',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Статус',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _userStatus?['status'] == 'online'
                                ? Colors.green
                                : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _userStatus?['status'] == 'online'
                              ? 'Онлайн'
                              : 'Оффлайн',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    if (_userStatus?['lastSeen'] != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Последняя активность: ${_formatDateTime(_userStatus!['lastSeen'])}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<AuthBloc>().add(const AuthSignOutRequested());
                },
                icon: const Icon(Icons.logout),
                label: const Text('Выйти'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }

  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return 'Неизвестно';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.day}.${dateTime.month}.${dateTime.year} '
          '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeString;
    }
  }
}

