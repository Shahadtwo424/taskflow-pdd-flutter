# 03 - Teknik Mimari (Technical Architecture)

## 1. Genel Mimari Yaklaşım
**TaskFlow** mobil uygulaması, sürdürülebilirlik, okunabilirlik ve test edilebilirlik ilkeleri doğrultusunda **Katmanlı Mimari (Layered Architecture)** ve **Repository Pattern** kullanılarak geliştirilecektir. Tüm veri işlemleri çevrimiçi olarak **Firebase** bulut altyapısı üzerinden yürütülür; yerel cihazda mock veya statik veri kullanılmaz.

## 2. Teknoloji Yığını (Tech Stack)
- **Mobil Framework:** Flutter (Dart)
- **Hedef Platform:** Android (isteğe bağlı olarak iOS uyumlu)
- **State Management:** Provider
- **Backend / Bulut Hizmetleri:** Firebase
  - **Firebase Authentication:** E-posta ve şifre ile kimlik doğrulama ve oturum yönetimi
  - **Cloud Firestore:** Gerçek zamanlı NoSQL veritabanı (15+ koleksiyon)
  - **Firestore Security Rules:** Backend seviyesinde rol ve yetki kontrolü
- **Dokümantasyon & PDD:** Markdown (`.md`)
- **Versiyon Kontrol:** Git & GitHub

## 3. Proje Klasör Yapısı (Folder Structure)
Proje, PDD dokümantasyonu ve Flutter kaynak kodlarını düzenli bir şekilde ayırır:

```text
taskflow-pdd-flutter/
├── docs/                                # Proje analiz ve tasarım dokümanları
├── modules/                             # Modül bazlı detaylı spesifikasyonlar
├── prompts/                             # Yapay zekâya verilen yapılandırılmış promptlar
├── lib/
│   ├── core/                            # Sabitler, tema, yardımcı sınıflar ve rotalar
│   │   ├── constants/
│   │   ├── theme/
│   │   └── utils/
│   ├── models/                          # Firestore veri modelleri (fromMap / toMap)
│   ├── services/                        # Firebase Auth ve Firestore servis katmanı
│   ├── repositories/                    # İş kuralları ve veri erişim soyutlaması
│   ├── providers/                       # State Management (ChangeNotifier) sınıfları
│   ├── screens/                         # 16 farklı kullanıcı arayüzü ekranı
│   ├── widgets/                         # Yeniden kullanılabilir ortak UI bileşenleri
│   └── main.dart                        # Uygulama giriş noktası
├── firestore.rules                      # Backend güvenlik kuralları
└── pubspec.yaml                         # Bağımlılık yönetimi
```

## 4. Veri Akış Mimarisi (Data Flow)
Uygulama içerisindeki tüm kullanıcı işlemleri şu tek yönlü akışı takip eder:
1. **Screen (UI):** Kullanıcı bir işlem başlatır (ör. görev oluşturma, süre onaylama).
2. **Provider:** İsteği alır, `Loading` durumunu aktif eder ve ilgili repository metodunu çağırır.
3. **Repository:** İş kurallarını (ör. görev bağımlılığı, bütçe %80 kontrolü) doğrular.
4. **Service:** Firebase Auth veya Cloud Firestore ile güvenli iletişim kurar.
5. **Firebase Security Rules:** İsteğin kullanıcının rolüne ve yetkisine uygun olup olmadığını sunucu tarafında denetler.
6. **UI Güncelleme:** Dönen sonuca göre ekran `Success`, `Empty` veya `Error` durumuna geçer.

## 5. Güvenlik ve Hata Yönetimi Stratejisi
- **Backend Doğrulaması:** Yetkisiz CRUD işlemleri Firestore Security Rules ile sunucu tarafında reddedilir.
- **Merkezi Hata Yönetimi:** `FirebaseAuthException` ve `FirebaseException` hataları yakalanarak kullanıcıya anlaşılır Türkçe mesajlara dönüştürülür.
- **Audit Trail:** Kritik işlemler (rol değişikliği, görev onayı/reddi, bütçe güncellemesi) otomatik olarak `activity_logs` koleksiyonuna yazılır.