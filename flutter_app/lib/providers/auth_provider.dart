import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());

class AuthState {
  final bool loading;
  final String? token;
  final String? role;
  AuthState({this.loading = false, this.token, this.role});

  AuthState copyWith({bool? loading, String? token, String? role}) => AuthState(
      loading: loading ?? this.loading, token: token ?? this.token, role: role ?? this.role);
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) { _loadFromStorage(); }

  final api = Api();

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('role');
    if (token != null) state = state.copyWith(token: token, role: role);
  }

  Future<bool> login(String email, String password) async {
    try {
      state = state.copyWith(loading: true);
      final resp = await api.post('/auth/login', {'email': email, 'password': password});
      final token = resp.data['token'];
      final role = resp.data['role'] ?? 'USER';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('role', role);
      state = state.copyWith(loading: false, token: token, role: role);
      return true;
    } catch (e) {
      state = state.copyWith(loading: false);
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    try {
      state = state.copyWith(loading: true);
      final resp = await api.post('/auth/register', {'email': email, 'password': password});
      final token = resp.data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      state = state.copyWith(loading: false, token: token, role: 'USER');
      return true;
    } catch (e) {
      state = state.copyWith(loading: false);
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    state = AuthState();
  }
}
