import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class InitializeUserEvent extends UserEvent {
  const InitializeUserEvent();
}

class SetCurrentUserEvent extends UserEvent {
  final UserModel user;

  const SetCurrentUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

class SetCurrentUserByIdEvent extends UserEvent {
  final String userId;

  const SetCurrentUserByIdEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class LogoutUserEvent extends UserEvent {
  const LogoutUserEvent();
}



