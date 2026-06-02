import 'package:flutter/material.dart';
import '../models/app_user.dart';

class AppStateProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Mock Authentication
  Future<void> loginAs(Role role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // simulate network

    if (role == Role.business) {
      _currentUser = AppUser(id: 'b1', name: 'Acme Logistics', role: Role.business);
    } else if (role == Role.driver) {
      _currentUser = AppUser(id: 'd1', name: 'John Doe', role: Role.driver);
    }

    _isLoading = false;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}