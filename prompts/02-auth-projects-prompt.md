# Prompt 02: Kimlik Doğrulama, Rol Yönetimi ve Proje Modülleri Geliştirme

## Hedef
`modules/01-auth-users.md` ve `modules/02-projects-milestones.md` spesifikasyonlarına tam uyumlu olarak kimlik doğrulama, rol bazlı erişim kontrolü (RBAC), çalışma alanları, kategoriler, projeler ve kilometre taşları katmanlarını geliştirmek.

## Yapay Zekâya Verilen Prompt

```text
Sen kıdemli bir Flutter ve Firebase yazılım mimarısın. `Prompt 01` ile oluşturulan `core`, `models`, `services` ve `widgets` katmanlarını kullanarak; `modules/01-auth-users.md`, `modules/02-projects-milestones.md` ve `docs/05-authentication-authorization.md` kurallarına %100 uygun şekilde ilk iki modülü aşağıdaki birebir dosya ve sınıf isimleriyle eksiksiz kodla:

1. Servis ve Repository Katmanı (`lib/services/` & `lib/repositories/`):
   - `lib/services/auth_service.dart` (`AuthService`): Firebase Auth ile e-posta/şifre giriş, kayıt, çıkış ve `authStateChanges` stream işlemlerini yönet.
   - `lib/repositories/repository_contract.dart`: Repository katmanı için temel soyut sözleşme/arayüz yapısını tanımla.
   - `lib/repositories/auth_repository.dart` (`AuthRepository`):
     - Yeni kayıtlarda `users/{uid}` dokümanını varsayılan `role: 'member'`, `hourlyRate: 0.0`, `isActive: true` alanlarıyla oluştur.
     - Giriş ve oturum dinleme sırasında `isActive == false` ise oturumu kapatıp Türkçe hata fırlat; `role` değerlerini `role_constants.dart` üzerinden `.trim()` ile normalize et.
     - `watchAllUsers()` ve `updateUserRoleAndRate(...)` (yalnızca `admin` için; değişikliği `activity_logs` koleksiyonuna kaydederek yap) metodlarını yaz.
   - `lib/repositories/project_repository.dart` (`ProjectRepository`):
     - `workspaces`, `categories`, `projects`, `project_members` ve `milestones` koleksiyonları için gerçek zamanlı stream (`watchProjects`, `watchProjectMembers`, `watchMilestones`, `watchWorkspaces`, `watchCategories`) ve CRUD metodlarını oluştur.
     - Proje ve ekip üyesi değişikliklerini `activity_logs` koleksiyonuna kaydet.

2. State Management (`lib/providers/`):
   - `lib/providers/app_state.dart` (`AppState`): Genel uygulama durumu ve aktif sekme/filtre koordinasyonunu yönet.
   - `lib/providers/auth_provider.dart` (`AuthProvider` extends `ChangeNotifier`): Oturum durumunu (`user`, `role`, `isAdmin`, `isTeamLead`, `isLoading`, `errorMessage`), giriş/kayıt/çıkış ve rol/ücret güncellemelerini yönet.
   - `lib/providers/project_provider.dart` (`ProjectProvider` extends `ChangeNotifier`): Projeler için arama sorgusu (`searchQuery`), durum filtresi (`all`, `active`, `completed`, `on_hold`) ve rol bazlı görünürlüğü (Admin tüm projeleri; Team Lead ve Member yalnızca üyesi/sorumlusu olduğu projeleri görür) yönet.

3. Ekranlar (`lib/screens/`):
   - `login_screen.dart` (`LoginScreen`) ve `register_screen.dart` (`RegisterScreen`): Form validasyonlu giriş ve kayıt ekranları.
   - `dashboard_screen.dart` (`DashboardScreen`): Rol bazlı özet istatistik kartları (`Aktif Proje`, `Tamamlanan`), aktif projeler listesi ve `admin` için çalışma alanı/kategori ile kullanıcı yönetimi kısayolları.
   - `projects_list_screen.dart` (`ProjectsListScreen`): Arama çubuğu ve `Tümü`, `Aktif`, `Tamamlanan`, `Beklemede` filtre çipli proje listesi.
   - `project_detail_screen.dart` (`ProjectDetailScreen`): Bütçe kullanım ilerleme çubuğu (`spentBudget / totalBudget`), ekip üyeleri listesi (`admin`/`team_lead` için `+ Üye ekle` butonu), kilometre taşları ve görevler geçiş kartları.
   - `create_edit_project_screen.dart` (`CreateEditProjectScreen`) ve `milestones_screen.dart` (`MilestonesScreen`): Yalnızca `admin` ve `team_lead` erişimli proje ve kilometre taşı yönetim ekranları.
   - `workspace_category_screen.dart` (`WorkspaceCategoryScreen`): Çalışma alanları (`workspaces`) ve proje kategorileri (`categories`) yönetim ekranı.
   - `users_roles_screen.dart` (`UsersRolesScreen`): Yalnızca `admin` erişimli rol (`admin`, `team_lead`, `member`) ve saatlik ücret (`hourlyRate`) yönetim ekranı.
   - `profile_settings_screen.dart` (`ProfileSettingsScreen`): Profil bilgisi güncelleme, `support_tickets` destek talebi oluşturma ve `Çıkış Yap` ekranı.

Kısıtlar: Tüm ekranlarda `LoadingWidget`, `ErrorStateWidget` ve `EmptyStateWidget` kullanılmalı; yetkisiz butonlar kullanıcı rolüne göre UI'da gizlenmelidir.
```