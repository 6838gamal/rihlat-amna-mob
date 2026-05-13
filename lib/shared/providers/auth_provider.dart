import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserModel {
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final bool isGuest;

  const UserModel({
    this.displayName,
    this.email,
    this.photoUrl,
    this.isGuest = true,
  });

  factory UserModel.guest() => const UserModel(isGuest: true);
}

class AuthState {
  final UserModel? user;
  final bool isLoading;

  const AuthState({this.user, this.isLoading = false});

  bool get isLoggedIn => user != null && !user!.isGuest;
  bool get isGuest => user == null || user!.isGuest;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  void continueAsGuest() {
    state = AuthState(user: UserModel.guest());
  }

  void signOut() {
    state = const AuthState();
  }

  void setLoading(bool val) {
    state = AuthState(user: state.user, isLoading: val);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
