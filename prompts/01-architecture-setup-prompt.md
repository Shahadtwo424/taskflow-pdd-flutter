# Prompt 01: Proje Mimarisi, Veri Modelleri ve Temel Yapı Kurulumu

## Hedef
`docs/` ve `modules/` dokümanlarına tam uyumlu olarak **TaskFlow** Flutter uygulamasının çekirdek katmanlarını (`core`, `models`, `services`, `widgets`, `firestore.rules`) deterministik ve tekrar üretilebilir şekilde oluşturmak.

## Yapay Zekâya Verilen Prompt

```text
Sen kıdemli bir Flutter ve Firebase yazılım mimarısın. `docs/03-technical-architecture.md`, `docs/04-database-design.md`, `docs/05-authentication-authorization.md` ve `docs/06-ui-ux-guidelines.md` dokümanlarındaki kurallara %100 uyarak TaskFlow uygulamasının temel altyapısını aşağıdaki birebir dosya ve sınıf isimleriyle oluştur:

1. Çekirdek Katman (`lib/core/`):
   - `lib/core/constants/collection_names.dart`: 15 Firestore koleksiyon adını (`users`, `workspaces`, `categories`, `projects`, `project_members`, `milestones`, `tasks`, `subtasks`, `task_dependencies`, `task_comments`, `time_logs`, `invoices`, `notifications`, `support_tickets`, `activity_logs`) `static const String` olarak tanımla.
   - `lib/core/constants/role_constants.dart`: Rol sabitlerini (`admin`, `team_lead`, `member`) ve rol normalizasyon (`.trim()`) yardımcısını tanımla.
   - `lib/core/constants/app_routes.dart`: Uygulama rota isimlerini sabit olarak tanımla.
   - `lib/core/rules/task_workflow_rules.dart`: Görev durum geçiş kuralları ve ön koşul (`dependsOnTaskId == 'approved'`) doğrulama kurallarını saf iş kuralı sınıfı olarak yaz.
   - `lib/core/rules/budget_rules.dart`: Maliyet hesaplama (`hours * hourlyRate`) ve %80 bütçe uyarı eşiği (`spentBudget >= totalBudget * 0.80`) kurallarını saf iş kuralı sınıfı olarak yaz.
   - `lib/core/theme/app_theme.dart` ve `lib/core/theme/status_colors.dart`: Material Design 3 açık tema ve görev/bütçe durum renklerini tanımla.
   - `lib/core/utils/error_handler.dart`: `FirebaseAuthException`, `FirebaseException` ve genel istisnaları Türkçe kullanıcı dostu mesajlara çeviren `ErrorHandler.from(Object error)` metodunu yaz.

2. Veri Modelleri (`lib/models/`):
   - Ortak yardımcı dosya `lib/models/model_utils.dart` (null-safe `Timestamp` <-> `DateTime` dönüştürücüleri) ile birlikte aşağıdaki 15 model dosyasını oluştur:
     - `user_model.dart` (`UserModel`)
     - `workspace_model.dart` (`WorkspaceModel`)
     - `category_model.dart` (`CategoryModel`)
     - `project_model.dart` (`ProjectModel`)
     - `project_member_model.dart` (`ProjectMemberModel`)
     - `milestone_model.dart` (`MilestoneModel`)
     - `task_model.dart` (`TaskModel`)
     - `subtask_model.dart` (`SubtaskModel`)
     - `task_dependency_model.dart` (`TaskDependencyModel`)
     - `task_comment_model.dart` (`TaskCommentModel`)
     - `time_log_model.dart` (`TimeLogModel`)
     - `invoice_model.dart` (`InvoiceModel`)
     - `notification_model.dart` (`NotificationModel`)
     - `support_ticket_model.dart` (`SupportTicketModel`)
     - `activity_log_model.dart` (`ActivityLogModel`)
   - Zorunlu Metod İmzası: Her modelde `factory XModel.fromMap(Map<String, dynamic> map, String documentId)`, `Map<String, dynamic> toMap()` ve `copyWith(...)` bulunmalıdır. İlişkisel alan isimleri (`uid`, `role`, `hourlyRate`, `isActive`, `workspaceId`, `ownerId`, `leadId`, `projectId`, `taskId`, `assignedTo`, `userId`, `hours`, `cost`, `status`, `isRead`, `notificationId`, `createdAt`) birebir korunmalıdır.

3. Temel Altyapı Servisi (`lib/services/firebase_service.dart`):
   - `FirebaseFirestore` ve `FirebaseAuth` örneklerini tek merkezden sağlayan `FirebaseService` sınıfını yaz.

4. Ortak UI Bileşenleri (`lib/widgets/`):
   - `loading_widget.dart` (`LoadingWidget`), `error_state_widget.dart` (`ErrorStateWidget` - `Tekrar Dene` butonlu) ve `empty_state_widget.dart` (`EmptyStateWidget`) bileşenlerini oluştur.

5. Backend Güvenliği (`firestore.rules`):
   - Proje kök dizininde `isAuthenticated()`, `getUserRole()`, `isAdmin()`, `isTeamLead()` yardımcı fonksiyonlarını içeren ve 15 koleksiyonun tamamını RBAC matrisine göre koruyan `firestore.rules` dosyasını yaz.

Kısıtlar: Mock/statik veri kesinlikle kullanma. Tüm dosyalar `flutter analyze` komutunda sıfır hata vermelidir.
```