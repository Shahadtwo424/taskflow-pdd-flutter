# Prompt 02: Kimlik Doğrulama, Rol Yönetimi ve Proje Modülleri Geliştirme

## Hedef
`modules/01-auth-users.md` ve `modules/02-projects-milestones.md` spesifikasyonlarına göre kimlik doğrulama, kullanıcı yönetimi, çalışma alanları, projeler ve kilometre taşları katmanlarını geliştirmek.

## Yapay Zekâya Verilen Prompt

```text
`modules/01-auth-users.md`, `modules/02-projects-milestones.md` ve `docs/05-authentication-authorization.md` kurallarını temel alarak TaskFlow uygulamasının ilk iki ana modülünü eksiksiz kodla:

1. Servis ve Repository Katmanı (`lib/services/` & `lib/repositories/`):
   - `AuthService` ve `AuthRepository`: Firebase Auth ile giriş/kayıt/çıkış, `users/{uid}` dokümanını varsayılan `member` rolü ile oluşturma, `isActive == false` kontrolü ve Admin rol/saatlik ücret güncellemesi (`activity_logs` kaydı ile birlikte).
   - `ProjectRepository`: Çalışma alanları (`workspaces`), kategoriler (`categories`), projeler (`projects`), ekip üyeleri (`project_members`) ve kilometre taşları (`milestones`) için gerçek zamanlı Firestore CRUD işlemleri.

2. State Management (`lib/providers/`):
   - `AuthProvider` ve `ProjectProvider` sınıflarını `ChangeNotifier` ile oluştur; arama ve durum filtrelemelerini yönet.

3. Ekranlar (`lib/screens/`):
   - `LoginScreen`, `RegisterScreen` (Form validasyonlu).
   - `DashboardScreen` (Rol bazlı özet istatistik kartları ve aktif projeler).
   - `ProjectsListScreen` (Arama ve `active`/`completed`/`on_hold` filtreli).
   - `ProjectDetailScreen` (Bütçe ilerleme çubuğu, ekip üyeleri ve kilometre taşları).
   - `CreateEditProjectScreen` ve `MilestonesScreen` (Yalnızca `admin` ve `team_lead` erişimli).
   - `UsersRolesScreen` (Yalnızca `admin` erişimli rol ve saatlik ücret yönetimi) ve `ProfileSettingsScreen` (`support_tickets` oluşturma destekli).

Kısıtlar: Tüm ekranlarda `LoadingWidget`, `ErrorStateWidget` ve `EmptyStateWidget` kullanılmalı; yetkisiz butonlar kullanıcı rolüne göre gizlenmelidir.
```