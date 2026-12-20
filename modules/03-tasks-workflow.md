# Modül 03: Görev Yönetimi, Bağımlılıklar ve Onay Süreci (Tasks & Workflow Module)

## 1. Modül Amacı
Bu modül; projeler altında görev (`tasks`) ve alt görev (`subtasks`) oluşturulmasını, görevler arası ön koşul bağımlılıklarının (`task_dependencies`) denetlenmesini, görev yorumlarını (`task_comments`) ve çok aşamalı görev onay akışını (**Approval Workflow**) yönetir.

## 2. İlgili Veritabanı Koleksiyonları
- `tasks`: Görev detayları, atanan üye, öncelik, durum (`status`) ve red sebebi (`rejectionReason`).
- `subtasks`: Ana göreve bağlı alt iş adımları ve tamamlanma durumları.
- `task_dependencies`: Görevler arası ön koşul ilişkileri (`taskId` → `dependsOnTaskId`).
- `task_comments`: Görev içi ekip iletişimi ve geri bildirim yorumları.
- `notifications`: Görev atama, onay ve red bildirimleri.
- `activity_logs`: Görev onaylama ve reddetme işlemlerinin denetim kaydı.

## 3. İlgili Ekranlar
1. **Tasks List Screen:** Kullanıcının veya projenin görevlerini listeleme, duruma (`pending`, `in_progress`, `under_review`, `approved`, `rejected`) ve önceliğe göre filtreleme.
2. **Task Detail & Comments Screen:** Görev açıklaması, ön koşul görevi bilgisi, durum güncelleme butonları, onay/red paneli ve yorum listesi.
3. **Create/Edit Task Screen (Admin & Team Lead):** Görev oluşturma, üye atama, kilometre taşına bağlama ve ön koşul görevi (`task_dependencies`) seçme.
4. **Subtasks Screen:** Göreve ait alt görevleri ekleme, düzenleme ve tamamlandı olarak işaretleme.

## 4. İş Kuralları ve Doğrulamalar
- **Onay Akışı (Approval Workflow):**
  - Yeni görev `pending` durumunda başlar.
  - Atanan `member` görevi `in_progress` durumuna alır ve tamamladığında `under_review` (İncelemede) durumuna gönderir.
  - `team_lead` veya `admin` görevi inceleyerek `approved` (Onaylandı) veya `rejected` (Reddedildi) olarak günceller.
  - Görev `rejected` yapılırsa zorunlu olarak `rejectionReason` (red sebebi) girilir ve üye görevi tekrar `in_progress` durumuna alıp düzeltebilir.
- **Görev Bağımlılığı Kuralı:** `task_dependencies` kaydı bulunan bir görev, ön koşul görevi (`dependsOnTaskId`) `approved` durumuna geçmeden `in_progress` yapılamaz; aksi halde kullanıcıya uyarı mesajı gösterilir.
- **Bildirim Tetikleyicisi:** Görev atandığında, onaylandığında veya reddedildiğinde ilgili üyeye otomatik `notifications` dokümanı oluşturulur.

## 5. Modül Kabul Kriterleri (Acceptance Criteria)
- [ ] Ön koşul görevi onaylanmamış bir görev `in_progress` durumuna alınamamalıdır.
- [ ] `member` rolü bir görevi doğrudan `approved` yapamamalı, yalnızca `under_review` durumuna gönderebilmelidir.
- [ ] Takım Lideri görevi reddettiğinde red sebebi kaydedilmeli ve üyeye bildirim düşmelidir.