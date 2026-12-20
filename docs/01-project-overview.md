# 01 - Proje Genel Bakış (Project Overview)

## 1. Proje Adı
**TaskFlow - Takım ve Proje Yönetim Sistemi**

## 2. Proje Amacı
TaskFlow, ekiplerin ve kurumların projelerini, görevlerini, alt görevlerini, çalışma sürelerini ve bütçe/fatura süreçlerini tek bir merkezi bulut platformu üzerinden yönetmelerini sağlayan bir mobil uygulamadır. Proje, yalnızca basit bir veri giriş-çıkış (CRUD) uygulaması değil; görev onay süreçleri, görev bağımlılıkları, otomatik bütçe hesaplaması ve rol tabanlı erişim kontrolü içeren gerçek bir iş senaryosu üzerine kurulmuştur.

## 3. Geliştirme Metodolojisi (PDD - Prompt Driven Development)
Bu proje, **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmektedir:
- Kodlamaya başlamadan önce tüm gereksinimler, veri modelleri, ekran tasarımları ve güvenlik kuralları `docs/`, `modules/` ve `prompts/` klasörlerinde Markdown (`.md`) formatında dokümante edilir.
- Yapay zekâya verilecek tüm komutlar bu dokümanlara dayandırılır.
- Proje mimarisinde yapılan her değişiklik, ilgili dokümanlarda güncellenerek kod ile dokümantasyon arasında tutarlılık korunur.

## 4. Hedef Kitle ve Kullanıcı Rolleri (Multi-Role)
Sistemde 3 temel kullanıcı rolü bulunmaktadır:
1. **Admin (Sistem Yöneticisi):** Çalışma alanlarını (workspaces), kullanıcıları, rolleri, kategorileri ve sistem genelindeki raporları ve aktivite loglarını (audit logs) yönetir.
2. **Takım Lideri (Team Lead):** Proje oluşturur, ekibe üye atar, görev ve kilometre taşı (milestone) tanımlar, görevleri inceler/onaylar (Approval Workflow) ve çalışma sürelerini onaylar.
3. **Üye (Member):** Kendisine atanan görevleri ve alt görevleri görüntüler, durumunu günceller, çalışma süresi (`time_logs`) girer, görevlere yorum ekler ve destek talebi oluşturur.

## 5. Proje Kapsamı ve Temel İş Kuralları
- **Görev Onay Süreci (Approval Workflow):** `Pending` → `In Progress` → `Under Review` → `Approved / Rejected`
- **Otomatik Bütçe ve Süre Hesaplama:** Onaylanan çalışma saatleri (`time_logs`), üyenin saatlik ücretiyle çarpılarak projenin harcanan bütçesinden otomatik düşülür.
- **Görev Bağımlılıkları (Task Dependencies):** Bir görev, bağlı olduğu ön koşul görevi onaylanmadan `In Progress` durumuna alınamaz.
- **Merkezi Bulut Altyapısı:** Tüm veriler Firebase Firestore üzerinde gerçek zamanlı olarak tutulur ve Firestore Security Rules ile backend seviyesinde korunur.

## 6. Proje Hedefleri (Teknik Kriterler)
- En az **15 ilişkisel Firestore koleksiyonu**
- En az **15 farklı mobil uygulama ekranı**
- Gerçek zamanlı **Firebase Authentication & Firestore Security Rules**
- Loading, Error ve Empty State durumlarının tüm ekranlarda yönetilmesi
- Android platformunda (gerçek cihaz veya emülatör) sorunsuz çalışma