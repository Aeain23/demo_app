import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, bool>((ref) => AuthNotifier());

class AuthNotifier extends StateNotifier<bool> {
  final ApiService apiService = ApiService();
  AuthNotifier() : super(false) {
    checkLogin();
  }

  Future<bool> login(String email, String password) async {
    final success = await apiService.login(email, password);
    state = success;
    return success;
  }

  Future<void> logout() async {
    await apiService.logout();
    state = false;
  }
    Future<void> checkLogin() async {
    final token = await apiService.storage.read(key: 'jwt');
    state = token != null;
  }
}
