import '../models/support_ticket_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;

  AuthService get service => _service;

  Future<UserModel> login(String email, String password) =>
      _service.signIn(email, password);

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) => _service.register(fullName: fullName, email: email, password: password);

  Future<void> resetPassword(String email) => _service.resetPassword(email);
  Future<void> logout() => _service.signOut();
  Future<UserModel?> getUser(String uid) => _service.getUser(uid);
  Stream<UserModel?> watchUser(String uid) => _service.watchUser(uid);
  Stream<List<UserModel>> watchUsers() => _service.watchUsers();

  Future<void> updateProfile(String uid, String fullName) =>
      _service.updateProfile(uid: uid, fullName: fullName);

  Future<void> updateUserByAdmin(
    UserModel previous, {
    required String role,
    required double hourlyRate,
    required bool isActive,
  }) => _service.updateUserByAdmin(
    previous: previous,
    role: role,
    hourlyRate: hourlyRate,
    isActive: isActive,
  );

  Future<void> createSupportTicket(SupportTicketModel ticket) =>
      _service.createSupportTicket(ticket);

  Stream<dynamic> authStateChanges() => _service.authStateChanges();
}
