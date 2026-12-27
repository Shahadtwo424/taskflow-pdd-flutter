import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/error_handler.dart';
import '../models/support_ticket_model.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({this._repository, UserModel? initialUser})
    : _user = initialUser;

  AuthRepository? _repository;
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _user;
  String _userSearch = '';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get user => _user;
  String get userSearch => _userSearch;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.role == 'admin';
  bool get isTeamLead => _user?.role == 'team_lead';
  bool get isMember => _user?.role == 'member';
  bool get canManageProjects => isAdmin || isTeamLead;

  Stream<List<UserModel>> watchUsers() =>
      _repository?.watchUsers() ?? const Stream.empty();

  List<UserModel> filterUsers(List<UserModel> users) {
    final query = _userSearch.trim().toLowerCase();
    if (query.isEmpty) return users;
    return users.where((item) {
      return item.fullName.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query);
    }).toList();
  }

  void setUserSearch(String value) {
    _userSearch = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
  }

  Future<bool> initialize() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      _user = null;
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _requireRepository().getUser(firebaseUser.uid);
      if (_user == null || !_user!.isActive) {
        await _requireRepository().logout();
        _user = null;
        _errorMessage = 'Hesabınız pasif durumdadır';
        return false;
      }
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _requireRepository().login(email, password);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await _requireRepository().register(
        fullName: fullName,
        email: email,
        password: password,
      );
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _requireRepository().resetPassword(email);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _requireRepository().logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateProfile(String fullName) async {
    if (_user == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await _requireRepository().updateProfile(_user!.uid, fullName);
      _user = await _requireRepository().getUser(_user!.uid);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserByAdmin(
    UserModel previous, {
    required String role,
    required double hourlyRate,
    required bool isActive,
  }) async {
    if (!isAdmin) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await _requireRepository().updateUserByAdmin(
        previous,
        role: role,
        hourlyRate: hourlyRate,
        isActive: isActive,
      );
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSupportTicket({
    required String subject,
    required String message,
  }) async {
    if (_user == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final ticket = SupportTicketModel(
        ticketId: FirebaseFirestore.instance
            .collection('support_tickets')
            .doc()
            .id,
        userId: _user!.uid,
        subject: subject.trim(),
        message: message.trim(),
        status: 'open',
        createdAt: DateTime.now(),
      );
      await _requireRepository().createSupportTicket(ticket);
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  AuthRepository _requireRepository() {
    return _repository ??= AuthRepository();
  }
}
