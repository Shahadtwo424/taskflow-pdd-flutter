# 05 - Kimlik Doğrulama ve Yetkilendirme (Authentication & Authorization)

## 1. Kimlik Doğrulama Mimarisi (Firebase Authentication)
**TaskFlow**, kullanıcı kimlik doğrulama ve oturum yönetimi için **Firebase Authentication (Email/Password)** kullanır:
- **Kayıt Olma (Register):** Yeni kayıt olan kullanıcıya Firebase Auth tarafından benzersiz bir `uid` atanır. Eşzamanlı olarak Firestore `users/{uid}` dokümanı oluşturulur ve varsayılan rolü `member` olarak atanır.
- **Giriş Yapma (Login):** Giriş başarılı olduğunda uygulamanın `AuthProvider` katmanı `users/{uid}` dokümanını okuyarak kullanıcının rolünü (`admin`, `team_lead`, `member`) ve aktiflik durumunu (`isActive`) yükler.
- **Oturum Koruma:** `isActive == false` olan pasif kullanıcıların sisteme erişimi engellenir.

## 2. Rol Tabanlı Yetki Matrisi (RBAC Matrix)

| Modül / İşlem | Admin | Takım Lideri (Team Lead) | Üye (Member) |
| :--- | :---: | :---: | :---: |
| Kullanıcı Rolü ve Saatlik Ücret Yönetimi | Tam Yetki (CRUD) | Sadece Okuma | Sadece Kendi Profili |
| Çalışma Alanları & Kategoriler | Tam Yetki (CRUD) | Sadece Okuma | Sadece Okuma |
| Proje Oluşturma & Bütçe Belirleme | Tam Yetki (CRUD) | Oluşturma / Düzenleme | Sadece Atandığı Projeler |
| Görev ve Kilometre Taşı Oluşturma | Tam Yetki (CRUD) | Tam Yetki (CRUD) | Sadece Okuma |
| Görev Durumu Güncelleme (`In Progress` / `Under Review`) | Evet | Evet | Sadece Kendi Görevi |
| Görev Onaylama / Reddetme (`Approved` / `Rejected`) | Evet | Evet | **Hayır** |
| Çalışma Süresi (`time_logs`) Girme | Evet | Evet | Evet |
| Çalışma Süresi Onaylama ve Fatura Oluşturma | Evet | Evet | **Hayır** |
| Aktivite Loglarını (`activity_logs`) Görüntüleme | Evet | **Hayır** | **Hayır** |

## 3. Backend Güvenlik Kuralları (Firestore Security Rules Taslağı)
Arayüzdeki buton gizlemelerine ek olarak tüm veri erişimleri sunucu tarafında **Firestore Security Rules** ile korunur:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() {
      return request.auth != null;
    }

    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role;
    }

    function isAdmin() {
      return isSignedIn() && getUserRole() == 'admin';
    }

    function isTeamLead() {
      return isSignedIn() && getUserRole() == 'team_lead';
    }

    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn() && request.auth.uid == userId;
      allow update: if isAdmin() || (request.auth.uid == userId && !request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'hourlyRate']));
      allow delete: if isAdmin();
    }

    match /projects/{projectId} {
      allow read: if isSignedIn();
      allow create, update: if isAdmin() || isTeamLead();
      allow delete: if isAdmin();
    }

    match /tasks/{taskId} {
      allow read: if isSignedIn();
      allow create, delete: if isAdmin() || isTeamLead();
      allow update: if isAdmin() || isTeamLead() || 
        (isSignedIn() && resource.data.assignedTo == request.auth.uid && 
         (!request.resource.data.diff(resource.data).affectedKeys().hasAny(['status']) || 
          request.resource.data.status in ['in_progress', 'under_review']));
    }

    match /time_logs/{logId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn();
      allow update: if isAdmin() || isTeamLead();
      allow delete: if isAdmin();
    }

    match /activity_logs/{activityId} {
      allow read: if isAdmin();
      allow create: if isSignedIn();
      allow update, delete: if false; // Denetim kayıtları değiştirilemez ve silinemez
    }
  }
}
```