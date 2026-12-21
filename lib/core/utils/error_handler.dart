import 'package:firebase_auth/firebase_auth.dart';

class ErrorHandler {
  const ErrorHandler._();

  static String fromFirebaseAuth(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Geçerli bir e-posta adresi girin.';
      case 'user-disabled':
        return 'Bu kullanıcı hesabı devre dışı bırakılmış.';
      case 'user-not-found':
        return 'Bu e-posta adresine ait bir hesap bulunamadı.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-posta veya şifre hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kullanımda.';
      case 'weak-password':
        return 'Şifre en az 6 karakter olmalıdır.';
      case 'too-many-requests':
        return 'Çok fazla başarısız deneme yapıldı. Daha sonra tekrar deneyin.';
      case 'network-request-failed':
        return 'İnternet bağlantınızı kontrol edin.';
      case 'requires-recent-login':
        return 'Bu işlem için tekrar giriş yapmanız gerekiyor.';
      default:
        return 'Kimlik doğrulama işlemi tamamlanamadı.';
    }
  }

  static String fromFirestore(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Bu işlemi gerçekleştirmek için yetkiniz bulunmuyor.';
      case 'not-found':
        return 'İstenen kayıt bulunamadı.';
      case 'already-exists':
        return 'Bu kayıt zaten mevcut.';
      case 'resource-exhausted':
        return 'İstek limiti aşıldı. Daha sonra tekrar deneyin.';
      case 'unauthenticated':
        return 'Bu işlem için oturum açmanız gerekiyor.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'Firebase hizmetine şu anda ulaşılamıyor. İnternet bağlantınızı kontrol edin.';
      case 'cancelled':
        return 'İşlem iptal edildi.';
      default:
        return 'Veri işlemi sırasında beklenmeyen bir hata oluştu.';
    }
  }

  static String from(Object error) {
    if (error is FirebaseAuthException) {
      return fromFirebaseAuth(error);
    }
    if (error is FirebaseException) {
      return fromFirestore(error);
    }
    return 'Beklenmeyen bir hata oluştu.';
  }
}
