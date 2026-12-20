# Modül 01: Kimlik Doğrulama ve Kullanıcı Yönetimi (Auth & Users Module)

## 1. Modül Amacı
Bu modül; kullanıcıların sisteme güvenli şekilde kayıt olmasını, giriş/çıkış yapmasını, rol tabanlı yönlendirilmesini (`admin`, `team_lead`, `member`) ve Admin tarafından kullanıcı rolleri ile saatlik ücretlerinin (`hourlyRate`) yönetilmesini kapsar.

## 2. İlgili Veritabanı Koleksiyonları
- `users`: Kullanıcı profil bilgileri, rol (`role`), saatlik ücret (`hourlyRate`) ve hesap durumu (`isActive`).
- `activity_logs`: Rol veya saatlik ücret değişikliklerinin denetim kaydı.
- `support_tickets`: Kullanıcıların profil ekranından oluşturduğu teknik destek talepleri.

## 3. İlgili Ekranlar
1. **Login Screen:** E-posta ve şifre doğrulaması ile oturum açma, şifre sıfırlama bağlantısı.
2. **Register Screen:** Ad-soyad, e-posta ve şifre ile yeni hesap oluşturma (varsayılan rol: `member`).
3. **Users & Roles Screen (Sadece Admin):** Tüm kullanıcıları listeleme, arama, rol değiştirme (`admin` / `team_lead` / `member`), saatlik ücret güncelleme ve hesabı aktif/pasif yapma.
4. **Profile & Settings Screen:** Kendi profil bilgilerini görüntüleme/güncelleme, destek talebi (`support_tickets`) açma ve güvenli çıkış (`Logout`).

## 4. İş Kuralları ve Doğrulamalar
- Yeni kayıt olan her kullanıcıya sistem otomatik olarak `member` rolü ve `isActive: true` atar.
- `isActive == false` olarak işaretlenen bir kullanıcı giriş yapmaya çalışırsa oturumu kapatılır ve *"Hesabınız pasif durumdadır"* uyarısı gösterilir.
- Kullanıcı kendi rolünü veya saatlik ücretini değiştiremez; bu işlem yalnızca `admin` rolü tarafından yapılabilir ve her değişiklik `activity_logs` koleksiyonuna kaydedilir.
- Hatalı şifre, geçersiz e-posta veya e-posta zaten kullanımda gibi `FirebaseAuthException` hataları Türkçe anlaşılır mesajlarla kullanıcıya gösterilir.

## 5. Modül Kabul Kriterleri (Acceptance Criteria)
- [ ] Geçerli bilgilerle kayıt olan kullanıcının `users/{uid}` dokümanı Firestore'da oluşmalıdır.
- [ ] Rol bazlı yönlendirme çalışmalı; `member` kullanıcısı `Users & Roles` ekranına erişememelidir.
- [ ] Admin tarafından yapılan rol ve saatlik ücret güncellemesi anlık olarak Firestore'a yansımalıdır.