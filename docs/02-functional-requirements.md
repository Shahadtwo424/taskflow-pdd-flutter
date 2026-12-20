# 02 - Fonksiyonel Gereksinimler (Functional Requirements)

## 1. Genel Bakış
Bu doküman, **TaskFlow - Takım ve Proje Yönetim Sistemi** mobil uygulamasının tüm fonksiyonel gereksinimlerini, ekran listesini ve temel iş akışlarını tanımlamaktadır.

## 2. Temel Fonksiyonel Gereksinimler (FR)

### FR-01: Kullanıcı Kimlik Doğrulama ve Oturum Yönetimi
- Kullanıcılar e-posta ve şifre ile kayıt olabilir (Register) ve giriş yapabilir (Login).
- Şifre sıfırlama ve güvenli çıkış (Logout) işlemleri desteklenir.
- Kullanıcının oturumu Firebase Authentication ile yönetilir.

### FR-02: Rol Tabanlı Erişim Kontrolü (Multi-Role)
- Sistemde **Admin**, **Takım Lideri (Team Lead)** ve **Üye (Member)** olmak üzere 3 rol bulunur.
- Her rol yalnızca yetkili olduğu ekranlara ve işlemlere (CRUD) erişebilir.
- Yetkisiz işlemler hem arayüzde hem de Firestore Security Rules tarafında engellenir.

### FR-03: Çalışma Alanı ve Proje Yönetimi
- **Admin:** Çalışma alanları (`workspaces`) ve kategoriler (`categories`) oluşturur ve yönetir.
- **Takım Lideri:** Proje (`projects`) oluşturur, bütçe belirler, ekip üyesi (`project_members`) ekler/çıkarır ve kilometre taşları (`milestones`) tanımlar.

### FR-04: Görev, Alt Görev ve Onay Süreci (Approval Workflow)
- Görevler (`tasks`) ve alt görevler (`subtasks`) oluşturulabilir, düzenlenebilir ve üyelere atanabilir.
- **İş Akışı:** `Pending` → `In Progress` → `Under Review` → `Approved / Rejected`.
- Bir görev `Rejected` edilirse Takım Lideri tarafından red sebebi yazılır.
- **Görev Bağımlılığı:** Ön koşul görevi `Approved` olmadan bağlı görev `In Progress` durumuna alınamaz.

### FR-05: Çalışma Süresi Takibi ve Otomatik Bütçe Hesaplama
- Üyeler görevler için çalışma süresi (`time_logs`) girer.
- Takım Lideri çalışma süresini onayladığında, `süre × üyenin saatlik ücreti` hesaplanarak projenin harcanan bütçesine eklenir ve ilgili fatura (`invoices`) kaydı güncellenir.
- Harcanan bütçe toplam bütçenin **%80**'ini geçtiğinde otomatik bildirim oluşturulur.

### FR-06: Yorumlar, Bildirimler ve Destek Talepleri
- Kullanıcılar görevler altına yorum (`task_comments`) ekleyebilir.
- Önemli işlemlerde (görev atama, onay, red, bütçe uyarısı) bildirim (`notifications`) oluşturulur.
- Kullanıcılar teknik sorunlar için destek talebi (`support_tickets`) açabilir.

### FR-07: Raporlama ve Aktivite Logları
- **Admin** ve **Takım Lideri**, proje ilerleme yüzdelerini ve bütçe durumlarını istatistik ekranında görüntüler.
- Sistemdeki tüm kritik işlemler otomatik olarak `activity_logs` koleksiyonuna kaydedilir.

## 3. Mobil Uygulama Ekranları Listesi (16 Ekran)

| No | Ekran Adı | Erişim Rolleri | Açıklama |
| :--- | :--- | :--- | :--- |
| 1 | Login Screen | Tümü | E-posta/şifre ile giriş ekranı |
| 2 | Register Screen | Tümü | Yeni kullanıcı kayıt ekranı |
| 3 | Dashboard (Ana Sayfa) | Tümü | Rol bazlı özet kartlar ve hızlı erişim |
| 4 | Projects List Screen | Tümü | Projelerin listelenmesi, arama ve filtreleme |
| 5 | Project Detail Screen | Tümü | Proje bilgileri, bütçe durumu ve üyeler |
| 6 | Create/Edit Project Screen | Admin, Team Lead | Proje oluşturma ve güncelleme formu |
| 7 | Tasks List Screen | Tümü | Görev listesi ve duruma göre filtreleme |
| 8 | Task Detail & Comments Screen | Tümü | Görev detayı, durum güncelleme ve yorumlar |
| 9 | Create/Edit Task Screen | Admin, Team Lead | Görev ekleme, bağımlılık ve üye atama |
| 10 | Subtasks Screen | Tümü | Göreve bağlı alt görevlerin yönetimi |
| 11 | Milestones Screen | Admin, Team Lead | Proje aşamalarının takibi |
| 12 | Time Logs Screen | Tümü | Çalışma süresi girişi ve onay listesi |
| 13 | Invoices & Budget Screen | Admin, Team Lead | Bütçe takibi ve fatura kayıtları |
| 14 | Users & Roles Screen | Admin | Kullanıcı listeleme ve rol yönetimi |
| 15 | Notifications Screen | Tümü | Sistem ve görev bildirimleri |
| 16 | Profile & Settings Screen | Tümü | Kullanıcı profili, destek talebi ve çıkış |

## 4. Arayüz Durum Yönetimi (UI States)
Tüm veri listeleyen ve backend ile haberleşen ekranlarda şu 3 durum zorunlu olarak ele alınır:
- **Loading State:** Veri yüklenirken gösterge (`CircularProgressIndicator` veya shimmer) gösterilir.
- **Error State:** Bağlantı veya yetki hatasında anlaşılır mesaj ve "Tekrar Dene" butonu sunulur.
- **Empty State:** Liste boş olduğunda bilgilendirici ikon ve metin gösterilir.