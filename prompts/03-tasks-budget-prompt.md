# Prompt 03: Görev Yönetimi, Bağımlılıklar, Çalışma Süresi ve Otomatik Bütçe Modülleri

## Hedef
`modules/03-tasks-workflow.md` ve `modules/04-timelogs-budget.md` spesifikasyonlarına tam uyumlu olarak görev yönetimi, bağımlılıklar, çalışma süreleri, otomatik bütçe hesaplama, anlık bildirimler ve ana uygulama kabuğunu (`AppShell` ve `main.dart`) tamamlamak.

## Yapay Zekâya Verilen Prompt

```text
Sen kıdemli bir Flutter ve Firebase yazılım mimarısın. `Prompt 01` ve `Prompt 02` ile oluşturulan katmanların üzerine inşa ederek; `modules/03-tasks-workflow.md` ve `modules/04-timelogs-budget.md` dokümanlarındaki iş kurallarına %100 uygun şekilde kalan modülleri aşağıdaki birebir dosya ve sınıf isimleriyle eksiksiz kodla:

1. Repository ve İş Mantığı Katmanı (`lib/repositories/`):
   - `lib/repositories/task_repository.dart` (`TaskRepository`): Görev (`tasks`), alt görev (`subtasks`), bağımlılık (`task_dependencies`) ve yorum (`task_comments`) için gerçek zamanlı stream (`watchTasks`, `watchSubtasks`, `watchDependencies`, `watchComments`) ve CRUD işlemleri.
     - Kural 1 (Görev Atama Bildirimi): Yeni görev oluşturulduğunda veya `assignedTo` değiştiğinde ilgili kullanıcıya `notifications` koleksiyonunda `type: 'task_assigned'`, `title: 'Yeni görev'`, `isRead: false` alanlarıyla otomatik bildirim oluştur.
     - Kural 2 (Ön Koşul Kontrolü): `task_workflow_rules.dart` kullanarak ön koşul görevi (`dependsOnTaskId`) `approved` olmadan bağımlı görevin `in_progress` yapılmasını engelle ve Türkçe `StateError` fırlat.
     - Kural 3 (Onay / Red Akışı): Görev durumları `pending`, `in_progress`, `in_review`, `approved`, `rejected` olmalıdır. `team_lead` veya `admin` görevi reddederse (`rejected`) zorunlu `rejectionReason` kaydet ve üyeye `notifications` dokümanı oluştur.
   - `lib/repositories/time_budget_repository.dart` (`TimeBudgetRepository`): Çalışma süresi (`time_logs`), fatura (`invoices`) ve bildirim (`notifications`) işlemleri (`watchTimeLogs`, `watchInvoices`, `watchNotifications`, `markNotificationRead`).
     - Kural 4 (Maliyet Hesaplama): `budget_rules.dart` kullanarak süre girildiğinde `calculatedCost = hours * hourlyRate` hesapla ve kaydı `status: 'pending'` olarak başlat.
     - Kural 5 (Atomik Bütçe & Uyarı Güncellemesi): Süre `approved` yapıldığında Firestore `WriteBatch` veya `Transaction` ile `calculatedCost` tutarını projenin `spentBudget` alanına ekle, ilgili `invoices` dokümanını güncelle ve `spentBudget >= totalBudget * 0.80` ise projenin `leadId` ve `admin` kullanıcılarına `type: 'budget_alert'` bildirimi oluştur.

2. State Management (`lib/providers/`):
   - `lib/providers/task_provider.dart` (`TaskProvider` extends `ChangeNotifier`) ve `lib/providers/time_budget_provider.dart` (`TimeBudgetProvider` extends `ChangeNotifier`) sınıflarını oluştur.

3. Kalan Ekranlar ve Ana Kabuk (`lib/screens/`):
   - `app_shell.dart` (`AppShell`): 5 sekmeli alt navigasyon çubuğuna (`Ana Sayfa`, `Projeler`, `Görevlerim`, `Bildirimler`, `Profil`) sahip ana uygulama kabuğu.
   - `home_screen.dart` (`HomeScreen`): Oturum durumuna göre `LoginScreen` veya `AppShell` yönlendirme yöneticisi.
   - `tasks_list_screen.dart` (`TasksListScreen`): Durum (`Tümü`, `Bekleyen`, `Devam Eden`, `İncelemede`, `Onaylanan`, `Reddedilen`) ve öncelik (`Tüm Öncelikler`, `Düşük`, `Orta`, `Yüksek`) filtreli görev listesi.
   - `task_detail_screen.dart` (`TaskDetailScreen`): Ön koşul durumu, üye için `Tamamlandı - İncelemeye Gönder`, `admin`/`team_lead` için onay/red paneli (zorunlu red sebebi dialogu), alt görevler, çalışma süreleri geçişi ve canlı `Yorumlar` bölümü.
   - `create_edit_task_screen.dart` (`CreateEditTaskScreen`): Yalnızca `admin` ve `team_lead` erişimli, ekip üyesi ve ön koşul görevi seçicili görev formu.
   - `subtasks_screen.dart` (`SubtasksScreen`): Alt görev ekleme ve tamamlama listesi.
   - `time_logs_screen.dart` (`TimeLogsScreen`): Üye saat girişi (`+`) ve Lider/Admin `Onayla`/`Reddet` aksiyonlu süre listesi.
   - `invoices_budget_screen.dart` (`InvoicesBudgetScreen`): Proje bütçe özeti ve fatura yönetimi ekranı.
   - `notifications_screen.dart` (`NotificationsScreen`): Okunmamış bildirimleri vurgulayan ve `Okundu` butonu ile `isRead: true` güncelleyen bildirim ekranı.

4. Uygulama Giriş Noktası (`lib/main.dart`):
   - `Firebase.initializeApp` sonrası `MultiProvider` ile `AppState`, `AuthProvider`, `ProjectProvider`, `TaskProvider` ve `TimeBudgetProvider` sınıflarını bağla ve `HomeScreen` ile başlat.

Kısıtlar: Tüm ekranlar birbirine navigasyon ile tam bağlı olmalı, hiçbir mock/statik veri kalmamalı ve `flutter analyze` hatasız tamamlanmalıdır.
```