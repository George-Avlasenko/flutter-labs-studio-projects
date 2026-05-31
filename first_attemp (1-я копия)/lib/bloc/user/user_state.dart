import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoaded extends UserState {
  final UserModel? currentUser;

  const UserLoaded(this.currentUser);

  @override
  List<Object?> get props => [currentUser];

  bool get isAdmin => currentUser?.isAdmin ?? false;
  bool get isManager => currentUser?.isManager ?? false;
}



