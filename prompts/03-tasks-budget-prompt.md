# Prompt 03: Görev Yönetimi, Bağımlılıklar, Çalışma Süresi ve Otomatik Bütçe Modülleri

## Hedef
`modules/03-tasks-workflow.md` ve `modules/04-timelogs-budget.md` spesifikasyonlarına göre kalan 7 ekranı, onay akışını, görev bağımlılıklarını ve otomatik bütçe hesaplama mantığını tamamlamak.

## Yapay Zekâya Verilen Prompt

```text
`modules/03-tasks-workflow.md` ve `modules/04-timelogs-budget.md` dokümanlarındaki iş kurallarına göre TaskFlow uygulamasının kalan iki modülünü (7 ekran) ve `main.dart` yönlendirmesini tamamla:

1. Repository ve İş Mantığı Katmanı (`lib/repositories/`):
   - `TaskRepository`: Görev (`tasks`), alt görev (`subtasks`), bağımlılık (`task_dependencies`) ve yorum (`task_comments`) CRUD işlemleri.
     * Kural 1: Ön koşul görevi (`dependsOnTaskId`) `approved` olmadan bağımlı görevin `in_progress` yapılmasını engelle ve Türkçe uyarı fırlat.
     * Kural 2: `team_lead` veya `admin` görevi reddederse (`rejected`) zorunlu `rejectionReason` kaydet ve üyeye `notifications` oluştur.
   - `TimeBudgetRepository`: Çalışma süresi (`time_logs`), fatura (`invoices`) ve bildirim (`notifications`) işlemleri.
     * Kural 3: Süre girildiğinde `calculatedCost = hours * hourlyRate` hesapla ve `pending` başlat.
     * Kural 4: Süre `approved` yapıldığında Firestore `WriteBatch` / `Transaction` ile `calculatedCost` tutarını projenin `spentBudget` alanına ekle, ilgili `invoices` dokümanını güncelle ve `spentBudget >= totalBudget * 0.80` ise `admin` ile `leadId` kullanıcılarına otomatik `budget_alert` bildirimi oluştur.

2. State Management (`lib/providers/`):
   - `TaskProvider` ve `TimeBudgetProvider` sınıflarını `ChangeNotifier` ile oluştur.

3. Kalan 7 Ekran (`lib/screens/`):
   - `TasksListScreen` (Durum ve öncelik filtreli).
   - `TaskDetailScreen` (Ön koşul durumu, onay/red paneli, red sebebi girişi ve yorumlar).
   - `CreateEditTaskScreen` (Yalnızca `admin` ve `team_lead` erişimli, ön koşul görevi seçicili).
   - `SubtasksScreen` (Alt görev ekleme ve tamamlama).
   - `TimeLogsScreen` (Üye saat girişi ve Lider/Admin onay listesi).
   - `InvoicesBudgetScreen` (Bütçe özeti ve fatura yönetimi).
   - `NotificationsScreen` (Sistem ve bütçe uyarıları).

4. Uygulama Giriş Noktası (`lib/main.dart`):
   - `MultiProvider` ile tüm provider'ları bağla ve oturum/rol durumuna göre başlangıç rotasını yönet.

Kısıtlar: Tüm 16 ekran birbirine navigasyon ile tam bağlı olmalı, hiçbir mock veri kalmamalıdır.
```