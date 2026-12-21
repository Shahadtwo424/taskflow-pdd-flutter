import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/collection_names.dart';
import '../core/constants/role_constants.dart';
import '../models/support_ticket_model.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserModel?> getUser(String uid) async {
    final snapshot = await _firestore
        .collection(CollectionNames.users)
        .doc(uid)
        .get();
    if (!snapshot.exists) return null;
    return UserModel.fromMap(snapshot.data()!, snapshot.id);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _firestore
        .collection(CollectionNames.users)
        .doc(uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.exists
              ? UserModel.fromMap(snapshot.data()!, snapshot.id)
              : null,
        );
  }

  Future<UserModel> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final user = await getUser(uid);
    if (user == null) {
      await _auth.signOut();
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Kullanıcı profili bulunamadı.',
      );
    }
    if (!user.isActive) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-disabled',
        message: 'Hesabınız pasif durumdadır',
      );
    }
    return user;
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final now = DateTime.now();
    final user = UserModel(
      uid: uid,
      fullName: fullName.trim(),
      email: email.trim(),
      role: RoleConstants.member,
      hourlyRate: 0,
      isActive: true,
      createdAt: now,
    );
    await _firestore
        .collection(CollectionNames.users)
        .doc(uid)
        .set(user.toMap());
    await credential.user!.updateDisplayName(fullName.trim());
    return user;
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile({
    required String uid,
    required String fullName,
  }) async {
    await _firestore.collection(CollectionNames.users).doc(uid).update({
      'fullName': fullName.trim(),
    });
  }

  Future<void> updateUserByAdmin({
    required UserModel previous,
    required String role,
    required double hourlyRate,
    required bool isActive,
  }) async {
    if (!RoleConstants.isValid(role)) {
      throw ArgumentError('Geçersiz kullanıcı rolü.');
    }
    if (hourlyRate < 0) {
      throw ArgumentError('Saatlik ücret negatif olamaz.');
    }
    await _firestore.runTransaction((transaction) async {
      final userRef = _firestore
          .collection(CollectionNames.users)
          .doc(previous.uid);
      transaction.update(userRef, {
        'role': role,
        'hourlyRate': hourlyRate,
        'isActive': isActive,
      });

      final logRef = _firestore.collection(CollectionNames.activityLogs).doc();
      transaction.set(logRef, {
        'activityId': logRef.id,
        'userId': _auth.currentUser?.uid ?? '',
        'action': 'USER_UPDATED',
        'targetCollection': CollectionNames.users,
        'targetId': previous.uid,
        'timestamp': Timestamp.now(),
        'changes': {
          'role': {'before': previous.role, 'after': role},
          'hourlyRate': {'before': previous.hourlyRate, 'after': hourlyRate},
          'isActive': {'before': previous.isActive, 'after': isActive},
        },
      });
    });
  }

  Stream<List<UserModel>> watchUsers() {
    return _firestore
        .collection(CollectionNames.users)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createSupportTicket(SupportTicketModel ticket) async {
    await _firestore
        .collection(CollectionNames.supportTickets)
        .doc(ticket.ticketId)
        .set(ticket.toMap());
  }
}
