# 06 - Arayüz ve Kullanıcı Deneyimi Rehberi (UI/UX Guidelines)

## 1. Genel Tasarım İlkeleri
**TaskFlow** mobil uygulaması, **Material Design 3** standartlarına uygun, sade, tutarlı ve tüm ekran boyutlarına duyarlı (responsive) bir arayüz sunar.

## 2. Renk Paleti ve Tipografi
- **Ana Renk (Primary):** Koyu Lacivert / İndigo (`#1E3A8A`) — Kurumsal güven ve odaklanma için.
- **Vurgu Rengi (Accent):** Canlı Turkuaz / Mavi (`#0284C7`) — Birincil eylem butonları (FAB, Onayla) için.
- **Durum Renkleri (Status Colors):**
  - `Pending`: Gri (`#64748B`)
  - `In Progress`: Mavi (`#2563EB`)
  - `Under Review`: Turuncu / Amber (`#D97706`)
  - `Approved`: Yeşil (`#16A34A`)
  - `Rejected`: Kırmızı (`#DC2626`)
- **Arka Plan:** Açık Gri / Beyaz (`#F8FAFC`) — Göz yorgunluğunu azaltan kart tabanlı yerleşim.

## 3. Zorunlu Ekran Durumları (UI State Yönetimi)
Backend (Firestore) ile haberleşen tüm ekranlarda şu 3 durum standart ortak bileşenlerle (`widgets/`) yönetilir:
1. **Loading State (`LoadingWidget`):** Veriler Firestore'dan çekilirken ekran ortasında `CircularProgressIndicator` ve bilgi metni gösterilir; çift tıklamayı önlemek için işlem butonları geçici olarak devre dışı bırakılır.
2. **Error State (`ErrorStateWidget`):** Ağ kesintisi, zaman aşımı veya Firestore yetki hatası (`permission-denied`) oluştuğunda anlaşılır Türkçe hata mesajı ve **"Tekrar Dene"** (Retry) butonu gösterilir.
3. **Empty State (`EmptyStateWidget`):** İlgili listede (ör. aktif proje, görev veya bildirim) henüz kayıt yoksa boş beyaz ekran yerine açıklayıcı ikon, mesaj ve (yetkili roller için) **"Yeni Ekle"** yönlendirmesi sunulur.

## 4. Form Doğrulama ve Kullanıcı Geri Bildirimi
- Tüm giriş, kayıt, proje ve görev oluşturma formlarında `Form` ve `TextFormField` doğrulamaları (boş alan kontrolü, geçerli e-posta, pozitif bütçe/saat değeri) zorunludur.
- Başarılı işlemlerde alt kısımda yeşil `SnackBar`, kritik silme veya görev reddetme işlemlerinde ise onay `AlertDialog` penceresi gösterilir.

## 5. Navigasyon ve Rol Bazlı Arayüz Uyarlaması
- Alt gezinme çubuğu (`BottomNavigationBar`): **Ana Sayfa (Dashboard)**, **Projeler**, **Görevlerim**, **Bildirimler** ve **Profil**.
- Kullanıcı rolüne (`admin`, `team_lead`, `member`) göre yetkisiz oluşturma (`+`) veya onaylama butonları arayüzde gizlenir.