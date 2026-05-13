import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityState {
  final bool isConnected;
  final String connectionType;

  const ConnectivityState({
    this.isConnected = true,
    this.connectionType = 'wifi',
  });
}

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  ConnectivityNotifier() : super(const ConnectivityState());

  void setConnected(bool val, {String type = 'wifi'}) {
    state = ConnectivityState(isConnected: val, connectionType: type);
  }
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityState>(
  (ref) => ConnectivityNotifier(),
);
