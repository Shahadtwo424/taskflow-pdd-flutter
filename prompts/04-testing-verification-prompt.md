# Prompt 04: Güvenlik, Hata Yönetimi ve Uçtan Uca Doğrulama (Verification & Testing)

## Hedef
Tüm `docs/` ve `modules/` kriterlerine göre üretilen **TaskFlow** kod tabanını güvenlik (`firestore.rules`), rol bazlı erişim (RBAC), UI durumları (`Loading`/`Error`/`Empty`) ve iş kuralları açısından denetleyip eksikleri gidermek.

## Yapay Zekâya Verilen Prompt

```text
Projedeki tüm kodları (`lib/` ve `firestore.rules`) `docs/` ve `modules/` klasörlerindeki kabul kriterlerine göre denetle ve aşağıdaki 5 kontrol maddesini doğrula:

1. Mimari ve Navigasyon Kontrolü:
   - Tanımlanan 16 ekranın tamamının çalıştığını, kırık rota (`Navigator`) veya ulaşılamayan ekran kalmadığını ve hiçbir yerde sahte/statik (`mock`) veri kullanılmadığını doğrula.

2. RBAC ve Firestore Güvenlik Kontrolü:
   - `firestore.rules` dosyasının `docs/05-authentication-authorization.md` tablosuyla birebir örtüştüğünü; `member` rolünün proje silemediğini, kendi görevini `approved` yapamadığını ve kendi çalışma süresini onaylayamadığını hem UI hem veritabanı seviyesinde kontrol et.

3. Kritik İş Kuralları Doğrulaması:
   - Ön koşul görevi (`task_dependencies`) onaylanmadan bağımlı görevin başlatılamadığını test et.
   - Reddedilen görevlerde (`rejected`) `rejectionReason` alanının zorunlu tutulduğunu doğrula.
   - Onaylanan `time_logs` kaydının `WriteBatch`/`Transaction` ile `spentBudget` ve `invoices` alanlarını güncellediğini ve %80 eşiğinde `budget_alert` bildirimi oluşturduğunu kontrol et.

4. UI Durumları ve Hata Yönetimi:
   - Firestore ile iletişim kuran her ekranda `LoadingWidget`, Türkçe mesajlı `ErrorStateWidget` (Tekrar Dene butonlu) ve `EmptyStateWidget` bileşenlerinin eksiksiz entegre edildiğini doğrula.

5. Temiz Kod ve Derleme Kontrolü:
   - `flutter analyze` komutunda sıfır derleme hatası (0 compile error) olduğunu doğrula ve varsa eksik import veya tip uyuşmazlıklarını düzelt.
```