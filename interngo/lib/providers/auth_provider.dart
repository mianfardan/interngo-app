import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String _selectedRole = 'seeker';
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String get selectedRole => _selectedRole;
  String? get errorMessage => _errorMessage;

  void selectRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final data = await ApiService.login(email, password);

    if (data['error'] != null) {
      _errorMessage = data['error'].toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }

    if (data['token'] != null) {
      await ApiService.saveToken(data['token'].toString());
      final u = data['user'] as Map<String, dynamic>;
      _currentUser = UserModel(
        id: u['id']?.toString() ?? '',
        name: u['name']?.toString() ?? '',
        email: u['email']?.toString() ?? '',
        role: u['role']?.toString() ?? 'seeker',
        phone: u['phone']?.toString(),
        bio: u['bio']?.toString(),
        university: u['university']?.toString(),
        company: u['company']?.toString(),
        skills: const [],
      );
      _selectedRole = _currentUser!.role;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Invalid email or password.';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signup(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final data = await ApiService.register({
      'name': name,
      'email': email,
      'password': password,
      'role': _selectedRole,
    });

    if (data['error'] != null) {
      _errorMessage = data['error'].toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }

    return login(email, password);
  }

  // FIX 3: Made logout async (was void, called with await in provider_profile_screen)
  Future<void> logout() async {
    _currentUser = null;
    _selectedRole = 'seeker';
    _errorMessage = null;
    await ApiService.clearToken();
    notifyListeners();
  }
}
