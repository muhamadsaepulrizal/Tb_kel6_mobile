import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'api_service.dart';

class AppState extends ChangeNotifier {
  late ApiService apiService;
  User? _currentUser;
  String? _token;
  bool _isDemoMode = true;
  String _apiUrl = 'http://localhost:8080';
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get isDemoMode => _isDemoMode;
  String get apiUrl => _apiUrl;
  bool get isLoading => _isLoading;

  static AppState of(BuildContext context) {
    return AppStateProvider.of(context);
  }

  AppState() {
    apiService = ApiService(baseUrl: _apiUrl, isDemoMode: _isDemoMode);
    loadSettings();
  }

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDemoMode = prefs.getBool('is_demo_mode') ?? true;
      _apiUrl = prefs.getString('api_url') ?? 'http://localhost:8080';
      _token = prefs.getString('auth_token');
      
      apiService = ApiService(baseUrl: _apiUrl, isDemoMode: _isDemoMode);
      if (_token != null) {
        apiService.setToken(_token);
        // Coba muat profil
        try {
          _currentUser = await apiService.getProfile();
        } catch (_) {
          // Token kedaluwarsa atau server offline, hapus token
          _token = null;
          apiService.setToken(null);
          prefs.remove('auth_token');
        }
      }
    } catch (_) {
      // SharedPreferences mungkin gagal di desktop tanpa symlink, abaikan saja
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleDemoMode(bool value) async {
    _isDemoMode = value;
    apiService.isDemoMode = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_demo_mode', value);
    } catch (_) {}
  }

  Future<void> updateApiUrl(String url) async {
    _apiUrl = url;
    apiService.baseUrl = url;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('api_url', url);
    } catch (_) {}
  }

  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final authResult = await apiService.register(name, email, password);
      _token = authResult.accessToken;
      _currentUser = authResult.user;
      apiService.setToken(_token);
      
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
      } catch (_) {}
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final authResult = await apiService.login(email, password);
      _token = authResult.accessToken;
      _currentUser = authResult.user;
      apiService.setToken(_token);

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
      } catch (_) {}
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await apiService.logout();
    } catch (_) {
      // Tetap bersihkan status di sisi lokal jika request gagal
    } finally {
      _token = null;
      _currentUser = null;
      apiService.setToken(null);
      
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
      } catch (_) {}
      
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfileName(String name) async {
    _isLoading = true;
    notifyListeners();
    try {
      final updatedUser = await apiService.updateProfile(name);
      _currentUser = updatedUser;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    if (!isAuthenticated) return;
    try {
      _currentUser = await apiService.getProfile();
      notifyListeners();
    } catch (_) {}
  }
}

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    if (provider == null) {
      throw Exception('AppStateProvider tidak ditemukan di dalam context.');
    }
    return provider.notifier!;
  }
}
