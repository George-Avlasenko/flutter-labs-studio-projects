import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/hive_service.dart';
import '../services/user_service.dart';

class UserSelector extends StatelessWidget {
  final UserService userService;

  const UserSelector({
    Key? key,
    required this.userService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final users = HiveService.getAllUsers();
    final currentUser = userService.currentUser;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Выберите пользователя',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...users.map((user) {
            final isSelected = currentUser?.id == user.id;
            return ListTile(
              selected: isSelected,
              selectedTileColor: Colors.red[50],
              leading: CircleAvatar(
                backgroundColor: _getRoleColor(user.role),
                child: Icon(
                  _getRoleIcon(user.role),
                  color: Colors.white,
                ),
              ),
              title: Text(user.name),
              subtitle: Text(_getRoleName(user.role)),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () {
                userService.setCurrentUser(user);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.manager:
        return Colors.orange;
      case UserRole.user:
        return Colors.blue;
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.manager:
        return Icons.manage_accounts;
      case UserRole.user:
        return Icons.person;
    }
  }

  String _getRoleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Администратор';
      case UserRole.manager:
        return 'Менеджер';
      case UserRole.user:
        return 'Пользователь';
    }
  }
}


