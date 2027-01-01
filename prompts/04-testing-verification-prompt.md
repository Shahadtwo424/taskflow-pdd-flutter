# Prompt 04: Güvenlik, Hata Yönetimi, Otomatik Testler ve Uçtan Uca Doğrulama

## Hedef
`Prompt 01–03` ile üretilen **TaskFlow** kod tabanını (`lib/`, `firestore.rules`, `test/`) tüm `docs/` ve `modules/` kabul kriterlerine göre sistematik olarak denetlemek, otomatik birim/widget/entegrasyon testlerini doğrulamak ve tüm katmanların deterministik tutarlılığını garanti altına almak.

## Yapay Zekâya Verilen Prompt

```text
Sen kıdemli bir Flutter ve Firebase kalite güvence (QA) ve güvenlik denetçisisin. Projedeki tüm kodları (`lib/`, `firestore.rules` ve `test/`) `docs/` ve `modules/` klasörlerindeki kabul kriterlerine göre satır satır denetle ve aşağıdaki 6 kontrol maddesini doğrula:

1. Mimari, Navigasyon ve Veri Tutarlılığı Kontrolü:
   - `lib/screens/` altındaki tüm ekranların `main.dart`, `HomeScreen` ve `AppShell` navigasyon yapısına eksiksiz bağlandığını, kırık rota (`Navigator`) veya ulaşılamayan ekran kalmadığını doğrula.
   - Hiçbir dosyada sahte/statik (`mock`) veri kullanılmadığını ve model alan isimlerinin (`uid`, `role`, `isRead`, `notificationId`, `assignedTo`, `spentBudget`) Firestore şemasıyla %100 eşleştiğini kontrol et.

2. RBAC ve Firestore Güvenlik Kontrolü (`firestore.rules`):
   - `firestore.rules` dosyasının `docs/05-authentication-authorization.md` tablosuyla birebir örtüştüğünü doğrula.
   - `member` rolünün proje oluşturamadığını/silemediğini, ekip üyesi ekleyemediğini, kendi görevini `approved` yapamadığını ve kendi `time_logs` kaydını onaylayamadığını hem UI katmanında hem `firestore.rules` seviyesinde kontrol et.
   - Kullanıcı rolü okumalarında `role_constants.dart` üzerinden `.trim()` normalizasyonu uygulandığını doğrula.

3. Kritik İş Kuralları ve Bildirim Doğrulaması:
   - `task_workflow_rules.dart` ve `TaskRepository` içinde ön koşul görevi (`task_dependencies`) `approved` olmadan bağımlı görevin `in_progress` yapılamadığını ve Türkçe `ErrorHandler` mesajı gösterildiğini doğrula.
   - Yeni görev atandığında (`task_assigned`), görev reddedildiğinde (`rejected` + zorunlu `rejectionReason`) ve bütçe %80 eşiğine ulaştığında (`budget_alert`) `notifications` dokümanlarının otomatik oluştuğunu doğrula.
   - `budget_rules.dart` ve `TimeBudgetRepository` içinde onaylanan `time_logs` kaydının Firestore `WriteBatch` veya `Transaction` ile `spentBudget` ve `invoices` alanlarını atomik güncellediğini kontrol et.

4. UI Durumları, Stream Hata Yönetimi ve Firestore İndeksleri:
   - Firestore dinleyen `StreamBuilder` yapılarında hata durumlarının sessizce yutulmadığını, tüm ekranlarda `LoadingWidget`, Türkçe mesajlı `ErrorStateWidget` (`Tekrar Dene` butonlu) ve `EmptyStateWidget` kullanıldığını doğrula.
   - `where` + `orderBy` içeren bileşik sorgular (özellikle `notifications` koleksiyonu için `userId` Ascending + `createdAt` Descending) için Firestore bileşik indeksinin tanımlı olduğunu doğrula.

5. Otomatik Test Paketi ve Derleme Kontrolü (`test/`):
   - Aşağıdaki test dosyalarının güncel uygulama mimarisiyle eksiksiz çalıştığını doğrula:
     - `test/unit/core_workflow_rules_test.dart` (`task_workflow_rules.dart` ve `budget_rules.dart` birim testleri)
     - `test/widget/common_ui_states_test.dart` (`LoadingWidget`, `ErrorStateWidget`, `EmptyStateWidget` testleri)
     - `test/widget/rbac_screens_test.dart` (Rol bazlı buton gizleme ve ekran erişim testleri)
     - `test/integration/workflow_navigation_test.dart` (Uçtan uca navigasyon ve iş akışı testleri)
     - `test/widget_test.dart`
   - `flutter analyze` ve `flutter test` komutlarının sıfır hata ile tamamlandığını doğrula.

6. Zorunlu Çıktı Formatı:
   - Önce 5 kontrol maddesi için `[Madde | Durum (GEÇTİ / DÜZELTİLDİ) | İlgili Dosyalar | Teknik Açıklama]` sütunlarından oluşan özet denetim tablosunu ver.
   - Yalnızca düzeltme gereken dosyalar için tam ve çalışır güncel kodu paylaş.
```