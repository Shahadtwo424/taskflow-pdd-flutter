# Prompt 01: Proje Mimarisi, Veri Modelleri ve Temel Yapı Kurulumu

## Hedef
`docs/` ve `modules/` dokümanlarına tam uyumlu olarak **TaskFlow** Flutter uygulamasının çekirdek katmanlarını (`core`, `models`, `services`, `widgets`, `firestore.rules`) oluşturmak.

## Yapay Zekâya Verilen Prompt

```text
Sen kıdemli bir Flutter ve Firebase mimarısın. `docs/03-technical-architecture.md`, `docs/04-database-design.md`, `docs/05-authentication-authorization.md` ve `docs/06-ui-ux-guidelines.md` dosyalarındaki kurallara %100 uyarak TaskFlow uygulamasının temel altyapısını oluştur:

1. Katmanlı Mimari & Klasörleme:
   - `lib/core/constants/`: Koleksiyon isimleri, rol sabitleri (`admin`, `team_lead`, `member`) ve uygulama rotaları.
   - `lib/core/theme/`: Material Design 3 tema ve durum renkleri.
   - `lib/core/utils/`: `FirebaseAuthException` ve `FirebaseException` hatalarını Türkçe kullanıcı dostu mesajlara çeviren merkezi hata yöneticisi (`ErrorHandler`).

2. Veri Modelleri (`lib/models/`):
   - Firestore'daki 15 koleksiyonun tamamı için (`UserModel`, `WorkspaceModel`, `CategoryModel`, `ProjectModel`, `ProjectMemberModel`, `MilestoneModel`, `TaskModel`, `SubtaskModel`, `TaskDependencyModel`, `TaskCommentModel`, `TimeLogModel`, `InvoiceModel`, `NotificationModel`, `SupportTicketModel`, `ActivityLogModel`) `fromMap` ve `toMap` metodlarına sahip Dart sınıflarını yaz.

3. Ortak UI Bileşenleri (`lib/widgets/`):
   - `LoadingWidget`, `ErrorStateWidget` (Tekrar Dene butonlu) ve `EmptyStateWidget` bileşenlerini oluştur.

4. Backend Güvenliği:
   - `firestore.rules` dosyasını RBAC yetki matrisine uygun olarak proje kök dizinine yaz.

Kısıtlar: Mock/statik veri kesinlikle kullanma. Tüm veri işlemleri Cloud Firestore uyumlu olmalıdır.
```