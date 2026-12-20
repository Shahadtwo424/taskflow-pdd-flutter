# Modül 02: Çalışma Alanı, Proje ve Kilometre Taşı Yönetimi (Projects & Milestones Module)

## 1. Modül Amacı
Bu modül; Admin tarafından çalışma alanları (`workspaces`) ve kategorilerin (`categories`) oluşturulmasını, Takım Lideri tarafından projelerin (`projects`), proje üyelerinin (`project_members`) ve proje kilometre taşlarının (`milestones`) yönetilmesini kapsar.

## 2. İlgili Veritabanı Koleksiyonları
- `workspaces`: Kurumsal veya ekip bazlı çalışma alanları.
- `categories`: Projeleri sınıflandırmak için kullanılan renk kodlu kategoriler.
- `projects`: Proje başlığı, açıklaması, toplam bütçesi (`totalBudget`), harcanan bütçesi (`spentBudget`), bitiş tarihi ve durumu.
- `project_members`: Projelere atanan ekip üyeleri ve proje içi rolleri.
- `milestones`: Projenin ana teslim aşamaları ve tamamlanma durumları.
- `activity_logs`: Proje ve bütçe oluşturma/güncelleme kayıtları.

## 3. İlgili Ekranlar
1. **Dashboard (Ana Sayfa):** Aktif projeler, yaklaşan teslim tarihleri ve rol bazlı özet istatistik kartları.
2. **Projects List Screen:** Projelerin listelenmesi, başlığa göre arama ve duruma (`active`, `completed`, `on_hold`) göre filtreleme.
3. **Project Detail Screen:** Proje özeti, bütçe ilerleme çubuğu (`spentBudget / totalBudget`), atanan ekip üyeleri ve kilometre taşları.
4. **Create/Edit Project Screen (Admin & Team Lead):** Yeni proje oluşturma, kategori seçme, bütçe belirleme ve ekip üyesi ekleme/çıkarma.
5. **Milestones Screen (Admin & Team Lead):** Proje aşamalarını oluşturma, tamamlama ve takip etme.

## 4. İş Kuralları ve Doğrulamalar
- Yeni proje oluşturulduğunda `spentBudget` değeri otomatik olarak `0` başlatılır ve `totalBudget` pozitif bir sayı olmalıdır.
- `member` rolündeki kullanıcılar yalnızca `project_members` koleksiyonunda atandıkları projeleri görüntüleyebilir.
- Proje silme yetkisi yalnızca `admin` rolüne aittir; `team_lead` kendi projesini düzenleyebilir ancak silemez.
- Bir projeye aynı kullanıcı birden fazla kez üye olarak eklenemez.

## 5. Modül Kabul Kriterleri (Acceptance Criteria)
- [ ] Admin çalışma alanı ve kategori oluşturabilmelidir.
- [ ] Takım Lideri yeni proje oluşturup ekip üyesi atayabilmelidir.
- [ ] Proje detay ekranında bütçe kullanım oranı ve kilometre taşları gerçek zamanlı güncellenmelidir.