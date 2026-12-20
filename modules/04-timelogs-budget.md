# Modül 04: Çalışma Süresi Takibi, Bütçe ve Fatura Yönetimi (Time Logs & Budget Module)

## 1. Modül Amacı
Bu modül; ekip üyelerinin görevler için çalışma süresi (`time_logs`) kaydetmesini, Takım Liderinin bu süreleri onaylamasını/reddetmesini, onaylanan sürelerin **otomatik bütçe hesaplaması** ile proje maliyetine (`spentBudget`) yansıtılmasını ve fatura (`invoices`) ile bütçe aşım uyarılarının (`notifications`) yönetilmesini kapsar.

## 2. İlgili Veritabanı Koleksiyonları
- `time_logs`: Görev bazlı girilen çalışma saatleri (`hours`), hesaplanan maliyet (`calculatedCost`) ve onay durumu (`approvalStatus`).
- `projects`: Projenin toplam bütçesi (`totalBudget`) ve güncellenen harcanan bütçesi (`spentBudget`).
- `users`: Maliyet hesaplamasında kullanılan üyenin saatlik ücreti (`hourlyRate`).
- `invoices`: Proje bazlı oluşturulan veya güncellenen fatura kayıtları.
- `notifications`: Bütçe %80 eşiği aşıldığında Admin ve Takım Liderine gönderilen uyarı bildirimleri.
- `activity_logs`: Süre onaylama, bütçe güncelleme ve fatura işlemlerinin denetim kaydı.

## 3. İlgili Ekranlar
1. **Time Logs Screen:** Üyelerin kendi görevleri için saat girişi yapması; Admin ve Takım Liderinin onay bekleyen (`pending`) süre kayıtlarını inceleyip onaylaması/reddetmesi.
2. **Invoices & Budget Screen (Admin & Team Lead):** Proje bazlı bütçe özetleri, kalan bütçe analizi ve fatura listesi/durum güncellemesi (`draft`, `issued`, `paid`).
3. **Notifications Screen:** Bütçe uyarıları ve sistem bildirimlerinin listelenmesi ve okundu olarak işaretlenmesi.

## 4. İş Kuralları ve Otomatik Hesaplama Mantığı
- **Maliyet Hesaplama Formülü:** Üye bir `time_log` kaydı oluşturduğunda sistem `calculatedCost = hours × user.hourlyRate` değerini otomatik hesaplar ve kaydı `pending` (Onay Bekliyor) durumunda başlatır.
- **Otomatik Bütçe Düşümü (Firestore Transaction / Batch):**
  - Takım Lideri veya Admin bir `time_log` kaydını `approved` yaptığında, `calculatedCost` tutarı ilgili projenin `spentBudget` alanına atomik olarak eklenir.
  - Aynı anda ilgili projenin `invoices` koleksiyonundaki taslak (`draft`) fatura tutarı güncellenir veya yeni fatura kaydı oluşturulur.
- **%80 Bütçe Uyarı Kuralı:** `spentBudget >= totalBudget * 0.80` koşulu gerçekleştiği anda, projenin `leadId` kullanıcısına ve `admin` rolündeki kullanıcılara otomatik olarak `budget_alert` tipinde `notifications` kaydı oluşturulur.
- **Yetki Kısıtı:** Bir üye kendi girdiği çalışma süresini onaylayamaz; onay işlemi yalnızca `team_lead` ve `admin` tarafından yapılabilir.

## 5. Modül Kabul Kriterleri (Acceptance Criteria)
- [ ] Onaylanmamış (`pending`) süre kayıtları projenin `spentBudget` değerini değiştirmemelidir.
- [ ] Süre onaylandığında `hours × hourlyRate` tutarı proje harcanan bütçesine otomatik eklenmelidir.
- [ ] Harcanan bütçe toplam bütçenin %80'ine ulaştığında otomatik bütçe uyarısı bildirimi oluşturulmalıdır.