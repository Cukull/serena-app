# Rencana Pengerjaan Lengkap Project **Serena** (Master Execution Plan)

> **Nama Proyek:** Serena — *Balance Your Mind, Study & Life* (*Progress Without Pressure*)
> **Tim:** Kelompok 3 — Program Studi Informatika, Universitas Sangga Buana YPKP Bandung (2026)
> **Platform Target:** Flutter 3.50 (Dart 3.14) — Android (utama) & iOS (cross-platform)
> **Sumber Kebenaran (Source of Truth):**
> 1. `Laporan_Capstone_Project_Kelompok_3_revisi_3.1.docx` (ruang lingkup akademik & target Minggu 8–14)
> 2. `serena-web/` (referensi desain UI/UX, token visual, layout, komponen, dan interaksi final)
> 3. `SERENA_TECH_STACK.md` & `NAVIGATION_FLOW.md` (arsitektur Flutter + Full GetX + Supabase)
> 4. `serena/supabase/` & `serena/lib/` (hasil audit menyeluruh kondisi aktual kode & database)

---

## Daftar Isi

1. [Penyelarasan Sumber Kebenaran (Rekonsiliasi Dokumen)](#1-penyelarasan-sumber-kebenaran-rekonsiliasi-dokumen)
2. [Hasil Audit Kondisi Aktual (As-Is State)](#2-hasil-audit-kondisi-aktual-as-is-state)
3. [Sistem Desain Final (100% Mengacu `serena-web`)](#3-sistem-desain-final-100-mengacu-serena-web)
4. [Arsitektur Aplikasi, Routing, & Skema Database Final](#4-arsitektur-aplikasi-routing--skema-database-final)
5. [Rencana Pengerjaan Berurutan (Fase 0 – Fase 9)](#5-rencana-pengerjaan-berurutan-fase-0--fase-9)
   - [Fase 0 — Stabilisasi Repo, Flutter 3.50 (`material_ui`), & Pembersihan Dead Code](#fase-0--stabilisasi-repo-flutter-350-material_ui--pembersihan-dead-code)
   - [Fase 1 — Perbaikan & Penguatan Backend Supabase (`serena/supabase`)](#fase-1--perbaikan--penguatan-backend-supabase-serenasupabase)
   - [Fase 2 — Fondasi Core, Model, Repository, & Perbaikan Bug Kritis](#fase-2--fondasi-core-model-repository--perbaikan-bug-kritis)
   - [Fase 3 — Penyempurnaan Autentikasi & Onboarding (Sesuai `serena-web`)](#fase-3--penyempurnaan-autentikasi--onboarding-sesuai-serena-web)
   - [Fase 4 — Beranda (Home Dashboard) 100% Data Nyata](#fase-4--beranda-home-dashboard-100-data-nyata)
   - [Fase 5 — Smart Planner & Task Management Lengkap (7 Subview `serena-web`)](#fase-5--smart-planner--task-management-lengkap-7-subview-serena-web)
   - [Fase 6 — Focus Zone, Soundscape, Focus Shield, & Focus Report](#fase-6--focus-zone-soundscape-focus-shield--focus-report)
   - [Fase 7 — Profil, Keamanan & Privasi, Progress & Analytics, Pencapaian, & Notifikasi](#fase-7--profil-keamanan--privasi-progress--analytics-pencapaian--notifikasi)
   - [Fase 8 — Pengujian Menyeluruh (Unit, Widget, & Integrasi)](#fase-8--pengujian-menyeluruh-unit-widget--integrasi)
   - [Fase 9 — Debugging, Optimasi, & Build Release APK](#fase-9--debugging-optimasi--build-release-apk)
6. [Pemetaan Jadwal (Minggu 8–14) & Pembagian Kerja Paralel](#6-pemetaan-jadwal-minggu-814--pembagian-kerja-paralel)
7. [Risiko Teknis, Guardrails Pengembangan, & Checklist Rilis](#7-risiko-teknis-guardrails-pengembangan--checklist-rilis)

---

## 1. Penyelarasan Sumber Kebenaran (Rekonsiliasi Dokumen)

Hasil audit menemukan beberapa perbedaan antar dokumen lama dan kode terbaru. Tabel berikut menetapkan **keputusan final yang mengikat seluruh implementasi**:

| Aspek | Perbedaan yang Ditemukan | Keputusan Final (Wajib Diikuti) |
|---|---|---|
| **Ruang Lingkup Tab & Fitur** | `SERENA_TECH_STACK.md` §2 masih mencantumkan Wellness (Mood, Habit, Sleep). Namun `NAVIGATION_FLOW.md`, `serena-web`, `serena/supabase/migrations/20261115125040_init.sql`, dan branch `feat/web-design-parity` sudah menghapus modul Wellness. | **4 Tab Utama (tanpa Wellness):** `Beranda` (tab 0), `Jadwal` (tab 1), `Fokus` (tab 2), `Profil/Akun` (tab 3) + fitur **Progress & Analytics**, **Pencapaian (Badges)**, **Soundscape**, **Focus Shield**, dan **Notifikasi Lokal**. |
| **Tipografi Desain** | `SERENA_TECH_STACK.md` §4 menyebut `Fraunces` + `DM Sans` (draft awal). Sementara `serena-web` dan `serena/lib/core/theme/app_typography.dart` menggunakan **`Plus Jakarta Sans`** (body/UI) + **`Playfair Display`** (display serif). | **Gunakan `Plus Jakarta Sans` + `Playfair Display`** (100% mengikuti `serena-web` via `google_fonts`). Ganti `DM Serif Display` pada `AppTypography.pageTitle` agar konsisten dengan `Playfair Display`. |
| **Backend & Notifikasi** | Laporan BAB II Tabel 2 menyebut *Supabase + Firebase (FCM)*, sedangkan `SERENA_TECH_STACK.md` §6, §10, §22 mengunci **Supabase-only + `flutter_local_notifications`** (tanpa Firebase untuk MVP). | **Gunakan 100% Supabase (Auth, PostgreSQL, RLS, Storage, RPC/Edge Function) + `flutter_local_notifications` + `timezone`** untuk seluruh pengingat lokal. Firebase tidak ditambahkan kecuali jika push server-driven benar-benar dibutuhkan pasca-MVP. |
| **Flutter SDK & `material_ui`** | Lingkungan pengembangan saat ini memakai **Flutter 3.50 (Dart 3.14)** yang mendeprekasi `package:flutter/material.dart` → `package:material_ui/material_ui.dart` (`FLUTTER3.30.-3.350.md` §4.3), sementara `get: ^4.6.6` (`GetMaterialApp`) masih membungkus `MaterialApp` SDK lama. | Gunakan `material_ui: ^1.12.0` di seluruh `lib/` dan `test/`, dan bungkus `GetMaterialApp.builder` dengan `Localizations.override(delegates: const [DefaultMaterialLocalizations.delegate])` + `Theme(data: AppTheme.light)` + `ScaffoldMessenger` agar `GetMaterialApp` & `material_ui` berjalan mulus bersama. |
| **Deep Link Auth** | `AUTH_FLOW.md` menulis `io.supabase.serena://login-callback`, sedangkan `auth_repository.dart` menggunakan `serena://login-callback`, dan `AndroidManifest.xml` mendukung keduanya. | Standarkan ke **`serena://login-callback`** untuk konfirmasi email & reset password (`serena://reset-password` atau parameter `type=recovery`), dan pastikan URL tersebut terdaftar di Supabase Dashboard → Auth → URL Configuration. |
| **Validasi Panjang Sandi** | `AppValidators.password` dan `AuthRepository` mensyaratkan **minimal 8 karakter**, sementara `LoginPage` dan `RegisterPage` menulis inline **minimal 6 karakter**. | Standarkan **minimal 8 karakter** di `RegisterPage` & `SettingsPage` (ubah sandi), gunakan satu sumber validator terpusat di `core/validators/validators.dart`. (Pada `LoginPage`, cukup validasi non-kosong atau minimal 6 agar akun lama tetap bisa masuk.) |
| **Android Build Toolchain** | Flutter 3.50 mensyaratkan minimum AGP 9.1.1 dan Gradle 9.5.0. Selain itu AGP membuang file `.env` karena pola `.*` di `ignoreAssetsPattern`. | Pertahankan konfigurasi yang sudah diperbaiki: **Gradle 9.5.0**, **AGP 9.3.1**, **KGP 2.4.20**, dan `androidResources { ignoreAssetsPattern = "!.svn:!.git:!.ds_store:!*.scc:!CVS:!thumbs.db:!picasa.ini:!*~" }` di `android/app/build.gradle.kts`. |

---

## 2. Hasil Audit Kondisi Aktual (As-Is State)

### 2.1 Audit Repositori, Konfigurasi, & Environment

1. **Status Git Merge Belum Selesai (`.git/MERGE_HEAD` aktif):**
   - Terdapat 6 entri *unmerged* di git index pasca merge `origin/feat/web-design-parity`: `lib/main.dart`, `lib/app/bindings/app_bindings.dart`, `lib/controllers/auth_controller.dart`, `lib/features/auth/login_page.dart`, `lib/features/auth/register_page.dart`, dan `lib/repositories/mood_repository.dart` (sudah dihapus di disk). Perlu `git add` / `git rm` dan commit penyelesaian merge.
2. **Status Migrasi Flutter 3.50 (`material_ui`):**
   - `material_ui: ^1.12.0` sudah ada di `serena/pubspec.yaml`, tetapi **0 file** di `serena/lib` maupun `serena/test` sudah dimigrasikan dari `package:flutter/material.dart` (karena proses `dart fix` sebelumnya terhenti).
3. **Dependensi di `serena/pubspec.yaml`:**
   - **Salah tempat:** `flutter_launcher_icons: ^0.14.4` berada di `dependencies` (seharusnya `dev_dependencies`).
   - **Terpasang tapi belum digunakan (0 import):** `dio`, `fl_chart`, `timezone`, `flutter_local_notifications`, `permission_handler`, `flutter_secure_storage`, `form_builder_validators`, `material_ui`, `mocktail`.
   - **Perlu ditambahkan untuk fitur Laporan Capstone:**
     - `audioplayers` atau `just_audio` (untuk **Soundscape**: Rain, Forest, White Noise, Ocean).
     - `image_picker` (untuk **Ganti Foto Profil** → Supabase Storage).
     - `wakelock_plus` (opsional/direkomendasikan untuk **Focus Shield** agar layar tetap menyala selama timer fokus).
     - `local_auth` (opsional jika Login Biometrik diaktifkan nyata di perangkat).
     - `google_sign_in` (jika Google OAuth diaktifkan penuh; saat ini masih stub).
4. **`AndroidManifest.xml` (`serena/android/app/src/main/AndroidManifest.xml`):**
   - **Belum ada** `<uses-permission android:name="android.permission.INTERNET" />` (wajib untuk **release APK** agar koneksi Supabase tidak gagal!).
   - Belum ada izin notifikasi Android 13+: `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`.
5. **Dead Code / File Tidak Terpakai di `serena/lib`:**
   - `lib/features/auth/bindings/landing_binding.dart` & `controller/landing_controller.dart`
   - `lib/features/auth/bindings/login_binding.dart` & `controller/login_controller.dart`
   - `lib/controllers/user_controller.dart` (terdaftar di `AppBindings` & `MainBinding`, tidak dipakai satu pun halaman)
   - `lib/models/task_category.dart` & `lib/models/user_goal.dart` (belum memiliki repository/controller/UI)
   - `lib/app/app_assets.dart` (`AppAssets.studyDesk` belum dipakai — cocok untuk layar sukses OTP Register/Forgot Password!)

---

### 2.2 Audit Backend Supabase (`serena/supabase`)

File eksisting: `migrations/20261115125040_init.sql` (8 tabel: `profiles`, `user_goals`, `task_categories`, `tasks`, `focus_sessions`, `notifications`, `achievements`, `user_achievements`), `migrations/20261115130500_grant_table_privileges.sql`, `erd.mmd`, `erd.html`, `render-erd.py`.

**Temuan Kritis & Kekurangan Backend:**

| Tingkat | Temuan | Lokasi / Dampak |
|---|---|---|
| **KRITIS** | Migrasi `20261115130500_grant_table_privileges.sql:12-15` melakukan `GRANT` pada 4 tabel yang sudah dihapus (`habits`, `habit_logs`, `mood_logs`, `sleep_logs`). | `supabase db reset` / deploy ke database bersih akan **langsung gagal** (`ERROR 42P01: relation "public.habits" does not exist`). |
| **TINGGI** | **Celah RLS `user_achievements`:** Policy `FOR ALL` + `GRANT INSERT/UPDATE/DELETE` untuk `authenticated`. | User dapat memalsukan semua badge/achievement sendiri lewat REST API. Seharusnya `SELECT` saja untuk client, unlock dilakukan via trigger/RPC `SECURITY DEFINER`. |
| **TINGGI** | **Celah RLS `tasks.category_id`:** Policy `tasks_owner` tidak memverifikasi bahwa `category_id` milik `auth.uid()`. | User A dapat menautkan `category_id` milik User B ke tugasnya. |
| **TINGGI** | **Self-delete pada `profiles`:** Policy `profiles_owner` adalah `FOR ALL` + `GRANT DELETE`. | User dapat menghapus baris `profiles` miliknya sendiri sementara akun `auth.users` masih aktif, merusak state auth/onboarding. |
| **TINGGI** | **Kolom `profiles` kurang lengkap** untuk layar `Info Pribadi` & `Keamanan` (`serena-web`). | Belum ada kolom: `phone`, `date_of_birth`, `university`, `major`, `nim`, `interests` (`text[]`), `is_active`, `deactivated_at`, `password_updated_at`. |
| **TINGGI** | **Kolom `tasks` & `focus_sessions` kurang lengkap** untuk 7 subview Planner & Focus Zone (`serena-web` & Laporan). | `tasks` belum punya `task_type` (`lecture`/`task`/`exam`/`project`/`other`), `course_name`, `lecturer`, `location_channel` (`room`/`lms`/`email`/`other`), `location_detail`, `scheduled_start`, `scheduled_end`, `snoozed_until`, `submitted_at`. `focus_sessions` belum punya `task_id` (FK ke `tasks`), `break_minutes`, `soundscape`, `focus_shield_enabled`. |
| **TINGGI** | **Tidak ada Supabase Storage bucket `avatars`** & RLS `storage.objects`. | Fitur upload/ganti foto profil tidak bisa disimpan ke server. |
| **TINGGI** | **Tidak ada RPC / Edge Function hapus akun (`delete_my_account`).** | Tombol "Hapus akun" di `SettingsPage` tidak dapat menghapus `auth.users` dari sisi client secara aman. |
| **SEDANG** | **Trigger hilang:** `user_goals` & `tasks` punya `updated_at` tanpa trigger `set_updated_at()`; tidak ada trigger `on_auth_user_updated` untuk sinkron email; tidak ada trigger evaluasi `user_achievements`. | `updated_at` tidak pernah terbarui; perubahan email membuat `profiles.email` usang; badge tidak pernah terbuka otomatis. |
| **SEDANG** | **Constraint & Index kurang:** `focus_sessions` tidak punya `CHECK (actual_minutes >= 0)` & `ended_at >= started_at`; `task_categories` tidak punya `UNIQUE(user_id, name)`; `tasks` kurang index `(user_id, created_at DESC)`, `(user_id, completed_at)`, `(category_id)`; `notifications` kurang partial index `WHERE is_read = false`; seed `achievements` masih `icon = NULL, criteria = '{}'`. | Risiko data tidak valid & query statistik lambat. |
| **RENDAH** | `set_updated_at()` belum memakai `SET search_path = ''`; RLS policy memakai `auth.uid()` langsung (bukan `(SELECT auth.uid())`); tidak ada `serena/supabase/config.toml`; `DATABASE_SCHEMA.md` & `DATABASE_ERD.md` tidak sinkron dengan SQL aktual. | Peringatan Supabase Security/Performance Linter & dokumentasi tidak akurat. |

---

### 2.3 Audit Frontend `serena/lib` vs Desain `serena-web` & Laporan Capstone

#### A. Bug Kritis yang Harus Segera Diperbaiki di `serena/lib`

1. **Keamanan — Password Plaintext di `GetStorage`** (`lib/controllers/auth_controller.dart:129-130`): `register()` menyimpan `pending_password` dalam bentuk teks polos ke `GetStorage` tidak terenkripsi. Wajib dihapus atau dipindah ke `flutter_secure_storage` (lebih baik gunakan alur OTP/deep link tanpa menyimpan sandi).
2. **Hardcoded Supabase URL & Anon Key** (`lib/main.dart:24-28`): Fallback `defaultUrl` dan `defaultKey` ditulis langsung di kode sumber.
3. **Isolasi Sesi Saat Logout** (`lib/controllers/auth_controller.dart:309-314`): `logout()` tidak mengosongkan `TaskController.tasks`, `FocusController.sessions`, timer fokus aktif, `MainController.tabIndex`, maupun flag statis `bootLoggedIn`/`bootOnboarded` → data user lama bocor ke user berikutnya.
4. **Lifecycle `TaskController` & `FocusController`**:
   - `TaskController` di-`Get.put` saat cold start sebelum login sehingga `onInit()` men-query `.eq('user_id', 'local_user')` (UUID tidak valid), dan **tidak pernah memuat ulang** data ketika user baru login!
   - `FocusController` tidak pernah memanggil `fetchSessions()` di `HomePage` maupun `StatsPage` — hanya `FocusHistoryPage` yang memanggilnya! Akibatnya statistik fokus di Home & Stats selalu kosong hingga user membuka Focus History.
   - `FocusController._record()` tidak punya `try/catch` → **crash/unhandled exception** saat menyelesaikan sesi fokus dalam kondisi offline.
5. **Kehilangan Data Offline (`TaskRepository`)** (`lib/repositories/task_repository.dart:39-40, 52, 107`): Tugas yang dibuat offline diberi ID `local_<microseconds>` dan langsung **terhapus/tertimpa** saat `fetchTasks()` berikutnya berhasil menarik data dari Supabase (belum ada *pending sync queue*).
6. **Bug Timezone UTC vs Lokal (`Task.fromJson`)** (`lib/models/task.dart:74-86`): `deadline`, `reminderAt`, `completedAt` diparse sebagai UTC tanpa `.toLocal()`, menyebabkan salah hitung warna/sisa waktu di `TaskDetailPage` dan `DeadlineCard`.
7. **Crash `showDatePicker` pada `EditTaskPage`** (`lib/features/planner/edit_task_page.dart:53-54`): `initialDate: _deadline ?? now, firstDate: now` melempar assertion error jika user mengedit tugas yang deadline-nya sudah lewat!
8. **Halaman Tidak Reaktif (`TaskDetailPage`)** (`lib/features/planner/task_detail_page.dart:14, 27`): `StatelessWidget` tanpa `Obx` → setelah edit di `EditTaskPage`, data di `TaskDetailPage` tetap basi.
9. **Tugas Tanpa Deadline Hilang di Planner** (`lib/features/planner/planner_page.dart:360`): Filter `_AgendaList` mengembalikan `false` jika `deadline == null`.
10. **Bug `AppPillField`** (`lib/core/widgets/app_pill_field.dart:74-84`): Ketika `obscure: true`, parameter `suffix` diabaikan sehingga ikon centang hijau konfirmasi kata sandi di `RegisterPage` tidak pernah tampil.
11. **Bug `ProfileRepository.updateProfile`** (`lib/repositories/profile_repository.dart:36-49`): Menelan error secara diam-diam dan tidak memperbarui `cached_profile_$userId` di `GetStorage`.
12. **Truncated Stats (`FocusRepository.fetchSessions`)**: Default `limit = 30` memotong data grafik mingguan & 6 bulanan di `StatsPage`.

#### B. Matriks Kesenjangan Layar (`serena/lib` vs `serena-web` & Laporan Capstone)

| Fitur / Layar | Status Saat Ini di `serena/lib` | Kesenjangan vs `serena-web` & Laporan Capstone |
|---|---|---|
| **Splash & Onboarding (3 Slide + Swipe)** | ✅ Modern (`splash_gate.dart`, `landing_page.dart`) | `onboarding_seen` ditulis terlalu dini di `main.dart` sebelum user selesai onboarding; tautan Syarat & Privasi belum interaktif; hapus dead `LandingBinding`/`LandingController`. |
| **Login (`login_page.dart`)** | 🟡 Parsial | Tombol Google Sign-In masih stub snackbar; belum ada halaman pemilihan akun Google / alur OAuth nyata; hapus dead `LoginBinding`/`LoginController`. |
| **Register (`register_page.dart` + `verify_page.dart`)** | 🟡 Parsial | Belum ada stepper 3 tahap (`Buat Akun` → `Verifikasi 6-box OTP + Timer 00:48 + Kirim Ulang` → `Verifikasi Berhasil` dengan ilustrasi `studyDesk`); bug ikon `✓` konfirmasi sandi di `AppPillField`; validasi sandi belum konsisten 8 karakter. |
| **Forgot Password (`forgot_password_page.dart`)** | 🟡 Parsial | Baru tahap kirim email; belum ada tahap Verifikasi OTP / halaman **Buat Kata Sandi Baru** saat deep link recovery dibuka + layar sukses. |
| **Kenalan Dulu (`onboarding_page.dart`)** | 🟡 Minimal | Baru 1 input teks; bisa diperkaya dengan chip saran tujuan + info akademik dasar opsional & penulisan ke `user_goals`. |
| **Beranda (`home_page.dart`)** | 🟡 Parsial (ada dummy!) | Visual sangat dekat `serena-web`, namun masih punya **fallback data dummy** (`3`, `2`, `1j 40m`, `Tugas Web Development`); ikon lonceng notifikasi non-interaktif; avatar belum pakai `avatarUrl`; belum ada pull-to-refresh & auto-fetch fokus. |
| **Planner / Jadwal (`planner_page.dart`)** | 🟡 Parsial | Baru punya kalender bulanan & filter dasar. Belum ada **Mode Mingguan (`Pekan Akademik` hero card + 7-day strip)**, **3 Tab terstruktur (`Lini Masa`, `Batas Waktu`, `Tugas`)**, **Ringkasan Tugas** dengan tip Pomodoro, tombol aksi cepat (**Konfirmasi**, **Nanti/Tunda**, **Mulai Fokus**), dan tugas tanpa deadline masih tersembunyi. Punya FAB ganda (header `+` & `FloatingActionButton`). |
| **Tambah & Edit Tugas (`create_task_page.dart`, `edit_task_page.dart`)** | 🔴 Raw Material | Masih pakai `AppBar` & `TextFormField` polos! Harus di-redesign 100% mengikuti `#subViewTambahTugas` `serena-web` (Jenis Tugas, Prioritas berwarna, Mata Kuliah + Dosen, Tanggal + **Jam**, Lokasi/Pengiriman LMS/Ruang/Email + detail, Catatan, Pengingat/Reminder) + perbaiki crash `showDatePicker` tanggal lampau. |
| **Detail Tugas & Detail Jadwal (`task_detail_page.dart`)** | 🟡 Parsial | Belum reaktif (`Obx`); belum ada kotak **Sisa Waktu Countdown** (pink), info 2 kolom (`Batas waktu` + `Pengumpulan/Ruang & Dosen`), slider ubah `progress` (0–100%), ubah status (`inProgress`/`completed`), tombol **Mulai Fokus untuk Tugas Ini**, serta varian tampilan **Detail Jadwal Kuliah** (dengan kartu tugas terkait). |
| **Flow A: Konfirmasi Pengumpulan** | ❌ Belum ada | Subview `serena-web`: periksa checklist 3 item + info tujuan LMS + layar sukses *Pengumpulan Terkonfirmasi* (menandai tugas `completed` + `submitted_at`). |
| **Flow B: Tunda Tugas (Snooze)** | ❌ Belum ada | Subview `serena-web`: pilih `30 menit lagi`, `1 jam lagi`, `Sore ini 16:00`, `Atur sendiri` + live preview pengingat + penjadwalan notifikasi lokal + layar *Penundaan Tersimpan*. |
| **Focus Zone (`focus_page.dart`, `pomodoro/deep/exam`, `focus_timer_view.dart`)** | 🟡 Parsial (50% di Laporan) | `FocusTimerView` menampilkan **tugas dummy hardcoded** (`SISTEM BASIS DATA · DR. LIA`); durasi istirahat (`5/10/15/20 mnt`) tidak berfungsi; belum ada fase hitung mundur istirahat; belum ada **Soundscape** (Rain, Forest, White Noise, Ocean); belum ada **Focus Shield** (anti-distraksi, wake-lock, konfirmasi keluar); timer belum tahan background/app killed. |
| **Focus Report / History (`focus_history_page.dart`)** | 🔴 Raw Material | Masih `ListTile` polos! Sesuai Laporan Gambar 15, harus menjadi **Laporan Fokus** dengan ringkasan, grafik durasi/jumlah sesi (Harian/Mingguan/Bulanan), status sesi (`completed`/`cancelled`), catatan, dan hapus riwayat. |
| **Statistik Produktivitas (`stats_page.dart`)** | 🟡 Parsial | Sudah modern, tetapi tidak auto-fetch sesi fokus, terpotong batas 30 sesi, teks insight masih hardcoded, grafik belum memakai `fl_chart`, dan belum ada tautan dari `ProfilePage`. |
| **Profil (`profile_page.dart`)** | 🔴 Hardcoded / Statis | 100% data dummy (`Yusup Arief Fauzi`, `12`, `14j`, `12`)! Belum terhubung ke `AuthController`/`ProfileRepository`/`TaskController`/`FocusController`; belum ada menu ke **Statistik** & **Pencapaian**; belum ada upload foto. |
| **Info Pribadi (`edit_profile_page.dart`)** | 🔴 Lokal / Tidak Disimpan | 100% state lokal hardcoded; `_save()` hanya `setState`; "Ganti foto" stub; belum simpan `phone`, `dob`, `university`, `major`, `nim`, `interests` ke Supabase. |
| **Keamanan & Privasi (`settings_page.dart`)** | 🔴 Lokal / Palsu | Semua 6 bottom sheet (Ubah sandi, 2FA, Biometrik, Sesi aktif, Nonaktifkan akun, Hapus akun) masih simulasi lokal; skor keamanan belum sinkron bobot `serena-web` (`30+25+30+15=100`); sheet Hapus Akun belum mewajibkan ketik `HAPUS`; masih ada teks sisa `"data wellbeingmu"`. |
| **Pencapaian / Badges (`achievements_page.dart`)** | 🔴 Stub (`TODO F7`) | Baru 8 baris placeholder; belum ada model, repo, logika unlock, UI modern, maupun tautan dari Profil. |
| **Notifikasi & Reminder (`notification_service.dart`)** | ❌ Belum ada | Package sudah terpasang, tabel DB sudah ada, tapi 0 baris kode di `lib/`; ikon lonceng di Home belum membuka Notification Center. |

---

## 3. Sistem Desain Final (100% Mengacu `serena-web`)

Seluruh widget baru dan hasil redesign **wajib** memakai token dari `lib/core/theme/` (dilarang hardcode hex di halaman).

### 3.1 Palet Warna & Gradien (`AppColors`)

| Kategori | Token | Nilai Hex / Gradien | Pemakaian di `serena-web` |
|---|---|---|---|
| **Kanvas Halaman** | `pageBgGradient` | `142°: #FAF7F2 → #EAF7FC (40%) → #F0EEFF (100%)` | Latar belakang utama seluruh halaman (`SerenaBackground`) |
| **Ambient Orbs (5 buah)** | `orbBlueTop`, `orbGreenTop`, `orbPurpleLeft`, `orbGreenMid`, `orbPurpleBottom` | `#63C7F7 (0.45)`, `#7ED957 (0.25)`, `#8B7CF8 (0.45)` + blur 30px + 5 titik kilau putih (`0.60`) | Lapisan dekoratif di belakang konten `SerenaBackground` |
| **Permukaan Kartu** | `white`, `surfaceSoft`, `surfaceInput` | `#FFFFFF`, `#F4F8FC`, `#F8FAFD` / `#FAFBFF` | Kartu utama, tile info detail, latar field input |
| **Brand & Aksen** | `primaryDeep`, `primaryBlue`, `primaryPurple`, `primaryViolet`, `primaryCyan` | `#14307A`, `#5BA8F5`, `#8B6CF0`, `#8B7CF8` / `#7C6BF0`, `#63C7F7` | Wordmark, tombol, border aktif, ikon |
| **Teks** | `textPrimary`, `textSecondary`, `textMuted`, `textLink` | `#1B2340` (`#142042` serif), `#6B7391` / `#64748B`, `#9BA3B8` / `#8C93AE`, `#1F6F78` (Home) / `#5B8DEF` (Auth/Planner) | Hierarki teks konsisten |
| **Semantik** | `success`, `warning`, `danger`, `dangerDark`, `infoBg`, `infoText` | `#10B981` / `#2DD4BF`, `#F59E0B` / `#D97706`, `#E5646B` / `#EF4444`, `#C2444C`, `#DCEBFB`, `#2F6DB5` | Status badge, prioritas, countdown, zona bahaya |
| **Gradien Hero Fokus & Profil** | `heroGradient` | `149°: #8B5CF6 → #5B8DEF (52%) → #2DD4BF` | Kartu Hero Fokus (Home) & Kartu Hero Profil |
| **Gradien Pekan Akademik** | `plannerHeroGradient` | `135°: #4F78F5 → #6E5BF5 (55%) → #8B4EF5` | Banner Pekan Akademik (Planner mode mingguan) |
| **Gradien Nav Aktif & CTA** | `primaryGradient` | `163°: #5BA8F5 → #8B6CF0` | Pill tab aktif Bottom Nav, tab periode Statistik, CTA utama |
| **Gradien Register/Sukses** | `emeraldGradient` | `135°: #34D399 → #10B981 (50%) → #059669` | Tombol Buat Akun & layar verifikasi berhasil |
| **Gradien Kartu Deadline** | `deadlineCardGradient` | `156°: #FFF7F7 → #FFEDEF` + border `#F2A2AA` | Kartu Tenggat Terdekat & tugas mendesak |
| **Gradien Progress Deadline** | `deadlineProgressGradient` | `90°: #F0708A → #E5646B` | Progress bar urgensi |

### 3.2 Tipografi (`AppTypography`)

- **Body & UI:** `GoogleFonts.plusJakartaSans` (weights 400, 500, 600, 700, 800)
- **Display Serif:** `GoogleFonts.playfairDisplay` (weights 700, 800, 900, italic) — untuk wordmark `SERENA`, quote splash, judul layar Auth (`25–26px`), serta judul subhalaman `Info Pribadi` & `Keamanan & Privasi` (`27px`).
- **Skala Kunci:**
  - Timer Sesi Tugas: `64px / w800` (`tabularFigures`, letter-spacing `-2`)
  - Timer Hero Home: `46px / w800` (`tabularFigures`, letter-spacing `-1`)
  - Greeting Home: `28px / w800`, Page Title: `26–27px / w700–800`
  - Judul Detail Kartu: `23px / w800`, Nilai Statistik: `24px / w800`
  - Judul Section: `18px / w800`, Judul Kartu: `15–15.5px / w800`
  - Body: `14–15px / w500`, Subtitle: `12.5–13.5px`, Label Nav: `11.5px / w600–700`, Eyebrow Uppercase: `10–12px / w700–800`.

### 3.3 Radius, Bayangan, Glassmorphism, & Layout

- **Asymmetric Hero Radius (ciri khas Serena):** `BorderRadius.only(topLeft: Radius.circular(44), topRight: Radius.circular(18), bottomRight: Radius.circular(44), bottomLeft: Radius.circular(18))` — digunakan pada Focus Hero Card & Profile Hero Card.
- **Radius Standar:** Card `20–24px`, Detail Card `28px`, Bottom Sheet top `30px`, Pill Input/Button `26px` / `9999px`, Floating Bottom Dock `34px` (item aktif `26px`).
- **Glassmorphism:** `ClipRRect` + `BackdropFilter(ImageFilter.blur(sigmaX: 16, sigmaY: 16))` + fill putih semi-transparan (`0.16–0.92`) + border putih semi-transparan.
- **Padding Halaman:** Horizontal `20px` (`24px` di Auth), bawah `120px` pada seluruh tab dalam `MainShell` agar konten tidak tertutup floating bottom dock (`height: 78px`).
- **Animasi (`flutter_animate` & CustomPainter):** Transisi masuk halaman (`fadeIn` + `slideY` 0.25–0.35s), pulsing status dot (`2s`), jam pasir interaktif (berputar & pasir mengalir), animasi bar chart (`0.6s` spring curve), bottom sheet slide-up (`0.25s`).

---

## 4. Arsitektur Aplikasi, Routing, & Skema Database Final

### 4.1 Peta Route GetX (`lib/app/app_routes.dart` & `app_pages.dart`)

```text
PUBLIC / AUTH (tanpa Bottom Navigation — dijaga AuthMiddleware agar user login langsung ke /main)
├── /landing            → LandingPage (SplashGate + 3 slide + Swipe-to-Start)
├── /login              → LoginPage (Email/Pass + Google OAuth)
├── /register           → RegisterPage (3-step: Form → 6-box OTP → Sukses)
├── /forgot-password    → ForgotPasswordPage (3-step: Email → OTP/Link → Reset Password → Sukses)
├── /reset-password     → ResetPasswordPage (deep link serena://login-callback?type=recovery)
├── /verify             → VerifyPage (fallback verifikasi email + resend + 6-box OTP)
└── /onboarding         → OnboardingPage (Kenalan Dulu: tujuan + info akademik opsional)

MAIN SHELL (IndexedStack 4 tab — dijaga AuthMiddleware)
└── /main               → MainShell (Floating Glass Dock)
    ├── Tab 0: HomePage        (Beranda)
    ├── Tab 1: PlannerPage     (Jadwal: Month/Week + Lini Masa / Batas Waktu / Tugas)
    ├── Tab 2: FocusPage       (Fokus: Pomodoro / Deep Focus / Exam + Soundscape + Focus Shield)
    └── Tab 3: ProfilePage     (Profil & Akun)

DETAIL ROUTES (push via Get.toNamed<void> — dijaga AuthMiddleware)
├── /notifications             → NotificationsPage (Notification Center dari ikon lonceng)
├── /planner/create            → CreateTaskPage (7-field form sesuai serena-web)
├── /planner/detail/:id        → TaskDetailPage (mendukung varian Detail Tugas & Detail Jadwal Kuliah)
├── /planner/edit/:id          → EditTaskPage (7-field form + status + progress)
├── /planner/confirm/:id       → ConfirmSubmissionPage (Flow A: Konfirmasi Pengumpulan → Sukses)
├── /planner/snooze/:id        → SnoozeTaskPage (Flow B: Tunda Tugas + pengingat → Tersimpan)
├── /focus/pomodoro            → PomodoroPage (delegasi ke FocusTimerView + argumen task opsional)
├── /focus/deep                → DeepFocusPage
├── /focus/exam                → ExamModePage
├── /focus/history             → FocusHistoryPage (Focus Report + grafik & riwayat)
├── /profile/stats             → StatsPage (Statistik Produktivitas / Weekly Analytics)
├── /profile/edit              → EditProfilePage (Info Pribadi + Upload Avatar + Minat & Vibes)
├── /profile/settings          → SettingsPage (Keamanan & Privasi + 6 Bottom Sheets)
└── /profile/achievements      → AchievementsPage (Pencapaian & Badges F7)
```

### 4.2 Arsitektur Layer & Aturan DI

```text
Widget / Page (Presentation only, pakai Obx)
      ↓
GetxController (State Rx, validasi flow, koordinasi antar-controller)
      ↓
Repository / Service (Supabase SDK, GetStorage/SecureStorage, Audio, Local Notifications)
      ↓
Supabase (PostgreSQL + RLS + Storage + Auth + RPC) & OS Native Services
```

- **Bindings:** Semua Repository (`lazyPut(fenix: true)`) dan Controller (`put` / `lazyPut`) didaftarkan di `AppBindings` (atau `MainBinding` saat masuk `/main`). **Dilarang memanggil `Get.put` di dalam widget.**
- **Lifecycle Auth → Data:** `TaskController`, `FocusController`, `ProfileController`/`UserController`, `NotificationController`, dan `AchievementController` mendengarkan perubahan `AuthController.user` (via `ever(auth.user, ...)`) sehingga data otomatis dimuat saat login dan otomatis dibersihkan saat logout.

### 4.3 Skema Database Final (Migrasi Baru yang Dibutuhkan)

Buat 2 perbaikan/migrasi SQL bersih di `serena/supabase/migrations/`:

1. **Perbaiki `20261115130500_grant_table_privileges.sql`:**
   - Hapus 4 baris `GRANT` untuk tabel yang sudah tidak ada (`habits`, `habit_logs`, `mood_logs`, `sleep_logs`).
   - Ubah `GRANT` pada `public.profiles` menjadi `SELECT, INSERT, UPDATE` (hapus `DELETE`).
   - Ubah `GRANT` pada `public.user_achievements` menjadi `SELECT` saja untuk `authenticated`.
   - Batasi `GRANT SELECT ON public.achievements` hanya ke `authenticated` (hapus `anon`).

2. **Tambahkan migrasi baru `20261206160000_serena_v2_schema_hardening.sql`:**
   - **Perluasan `public.profiles`:**
     - `phone text`, `date_of_birth date`, `university text`, `major text`, `nim text`, `interests text[] not null default '{}'`, `is_active boolean not null default true`, `deactivated_at timestamptz`, `password_updated_at timestamptz`.
   - **Perluasan `public.tasks` (mendukung seluruh field Planner `serena-web`):**
     - Enum baru `task_type` (`'lecture'`, `'task'`, `'exam'`, `'project'`, `'other'`) dengan default `'task'`.
     - Enum baru `location_channel` (`'room'`, `'lms'`, `'email'`, `'other'`).
     - Kolom tambahan: `task_type task_type not null default 'task'`, `course_name text`, `lecturer text`, `location_channel location_channel`, `location_detail text`, `scheduled_start timestamptz`, `scheduled_end timestamptz`, `snoozed_until timestamptz`, `submitted_at timestamptz`.
   - **Perluasan `public.focus_sessions` (mendukung Focus Zone, Soundscape, Focus Shield, & tautan tugas):**
     - Kolom tambahan: `task_id uuid references public.tasks(id) on delete set null`, `break_minutes int not null default 5 check (break_minutes >= 0)`, `soundscape text`, `focus_shield_enabled boolean not null default false`.
     - Constraint baru: `check (actual_minutes is null or actual_minutes >= 0)` dan `check (ended_at is null or ended_at >= started_at)`.
   - **Tabel baru `public.user_preferences` (1:1 dengan `auth.users`):**
     - `user_id uuid primary key references auth.users(id) on delete cascade`, `biometric_enabled boolean not null default false`, `two_factor_enabled boolean not null default false`, `task_reminder_enabled boolean not null default true`, `focus_break_reminder_enabled boolean not null default true`, `default_focus_minutes int not null default 25`, `default_break_minutes int not null default 5`, `default_soundscape text`, `focus_shield_default boolean not null default false`, `updated_at timestamptz not null default now()`.
   - **Triggers & Functions (dengan `SET search_path = ''`):**
     - Perbaiki `public.set_updated_at()` dengan `set search_path = ''`.
     - Pasang trigger `trg_user_goals_updated`, `trg_tasks_updated`, `trg_user_preferences_updated`.
     - Tambah `on_auth_user_updated` pada `auth.users` untuk menyinkronkan perubahan `email` & `avatar_url` ke `public.profiles`.
     - Tambah trigger `trg_eval_task_achievements` (pada `tasks` saat `status = 'completed'`) & `trg_eval_focus_achievements` (pada `focus_sessions` saat `status = 'completed'`) dengan `SECURITY DEFINER` untuk memperbarui `user_achievements` secara otomatis.
     - Tambah RPC `public.delete_my_account()` (`SECURITY DEFINER`) untuk menghapus akun `auth.uid()` secara bersih (cascade seluruh data terkait).
   - **Hardening RLS & Performance (`(SELECT auth.uid())`):**
     - Perbarui semua policy memakai `(select auth.uid())`.
     - Policy `profiles_owner`: pisahkan menjadi `SELECT`, `INSERT`, `UPDATE` (tanpa `DELETE`).
     - Policy `tasks_owner`: tambahkan verifikasi `WITH CHECK` bahwa `category_id IS NULL OR EXISTS (SELECT 1 FROM public.task_categories c WHERE c.id = category_id AND c.user_id = (SELECT auth.uid()))`.
     - Policy `user_achievements_select`: `FOR SELECT USING ((SELECT auth.uid()) = user_id)` (client tidak bisa insert/update/delete langsung).
     - Policy `achievements_read`: `FOR SELECT TO authenticated USING (true)`.
   - **Indexes & Constraints Tambahan:**
     - `unique (user_id, lower(name))` pada `task_categories`.
     - `idx_tasks_category`, `idx_tasks_user_created (user_id, created_at DESC)`, `idx_tasks_user_completed (user_id, completed_at)`.
     - `idx_focus_task (task_id)`, `idx_notifications_unread (user_id) WHERE is_read = false`.
     - `CHECK (progress >= 0)` pada `user_achievements`.
   - **Supabase Storage (`avatars` bucket):**
     - Buat bucket `avatars` (`public = true`, limit 5 MB, MIME `image/jpeg`, `image/png`, `image/webp`) + RLS `storage.objects` agar user hanya bisa upload/update/delete di folder `${auth.uid()}/...`.
   - **Seed `achievements` Lengkap (minimal 8 badge dengan `icon` & `criteria`):**
     - `first_task` (1 tugas), `task_10` (10 tugas), `task_25` (25 tugas), `focus_1` (1 sesi fokus), `focus_3` (3 sesi fokus), `focus_10` (10 sesi fokus), `focus_hour_5` (300 menit fokus), `streak_7` (7 hari beruntun).

---

## 5. Rencana Pengerjaan Berurutan (Fase 0 – Fase 9)

> **Prinsip Eksekusi:** Kerjakan **berurutan dari Fase 0 hingga Fase 9**. Jangan melompat ke UI sebelum fase fondasi (Git, `material_ui`, Supabase, Model/Repo/Bug Kritis) beres. Setelah setiap fase, jalankan quality gate: `flutter analyze lib test` dan `flutter test`.

---

### Fase 0 — Stabilisasi Repo, Flutter 3.50 (`material_ui`), & Pembersihan Dead Code

**Tujuan:** Menghasilkan baseline proyek yang bersih, 0 konflik git, 0 warning/error `flutter analyze`, dan siap menerima fitur baru.

1. **Selesaikan status Git Merge:**
   - Verifikasi 0 marker konflik (`<<<<<<<`, `=======`, `>>>>>>>`) di seluruh repo.
   - Stage 5 file terselesaikan (`main.dart`, `app_bindings.dart`, `auth_controller.dart`, `login_page.dart`, `register_page.dart`) dan `git rm serena/lib/repositories/mood_repository.dart`, lalu commit merge.
2. **Selesaikan Migrasi `material_ui` (Flutter 3.50):**
   - Jalankan `dart fix --apply --code=migrate_design_widgets` lalu `dart fix --apply --code=directives_ordering` di folder `serena/`.
   - Adaptasi `serena/lib/app/app.dart`: hapus `theme: AppTheme.light` dari `GetMaterialApp`, pasang `Localizations.override(delegates: const [DefaultMaterialLocalizations.delegate])` → `Theme(data: AppTheme.light)` → `ScaffoldMessenger` → `SplashGate` di dalam `GetMaterialApp.builder`.
   - Adaptasi 5 file test (`auth_navigation_test.dart`, `home_agenda_test.dart`, `main_shell_test.dart`, `onboarding_smoke_test.dart`, `profile_design_smoke_test.dart`) memakai helper wrapper `GetMaterialApp` yang sama (atau buat `test/helpers/test_app.dart`).
3. **Rapikan `serena/pubspec.yaml` & `AndroidManifest.xml`:**
   - Pindahkan `flutter_launcher_icons` ke `dev_dependencies`.
   - Tambahkan paket yang diperlukan untuk fase berikutnya: `audioplayers` (Soundscape), `image_picker` (Upload Avatar), `wakelock_plus` (Focus Shield), `local_auth` (opsional Biometrik). Hapus `dio` jika semua akses ke Supabase memakai `supabase_flutter`.
   - Di `serena/android/app/src/main/AndroidManifest.xml`, tambahkan:
     - `<uses-permission android:name="android.permission.INTERNET" />`
     - `<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />`
     - `<uses-permission android:name="android.permission.VIBRATE" />`
     - `<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />`
     - `<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />`
4. **Hapus Dead Code & Perbaiki `AuthMiddleware`:**
   - Hapus file tidak terpakai: `landing_binding.dart`, `landing_controller.dart`, `login_binding.dart`, `login_controller.dart`, serta hapus referensinya di `app_pages.dart`.
   - Pasang `AuthMiddleware()` pada rute publik (`/login`, `/register`, `/forgot-password`, `/landing`) di `app_pages.dart` agar branch redirect user yang sudah login (`auth_middleware.dart:25-27`) aktif bekerja.
   - Hapus `MainBinding` yang duplikat atau jadikan `AppBindings` sebagai satu-satunya tempat registrasi DI yang bersih.
   - Perbaiki seluruh lint warning/info eksisting di `serena/lib` (target: `flutter analyze lib test` → **0 issues**).

**Kriteria Selesai Fase 0:**
- `git status` bersih tanpa unmerged files.
- `flutter analyze lib test` → `No issues found!`.
- `flutter build apk --debug` berhasil tanpa error.

---

### Fase 1 — Perbaikan & Penguatan Backend Supabase (`serena/supabase`)

**Tujuan:** Memastikan seluruh tabel, kolom, storage, trigger, RPC, dan kebijakan keamanan RLS siap menopang 100% fitur aplikasi.

1. **Perbaiki Migrasi Grant yang Rusak:**
   - Edit `serena/supabase/migrations/20261115130500_grant_table_privileges.sql` sesuai §4.3 (hapus tabel wellness, batasi `profiles` tanpa `DELETE`, `user_achievements` `SELECT` saja, `achievements` untuk `authenticated` saja).
2. **Buat Migrasi Baru `serena/supabase/migrations/20261206160000_serena_v2_schema_hardening.sql`:**
   - Terapkan seluruh penambahan kolom (`profiles`, `tasks`, `focus_sessions`), tabel `user_preferences`, bucket Storage `avatars` + RLS, trigger `updated_at` & `on_auth_user_updated`, trigger auto-unlock `user_achievements`, RPC `delete_my_account()`, perbaikan RLS `(SELECT auth.uid())`, index tambahan, dan seed 8 `achievements` lengkap.
3. **Tambahkan `serena/supabase/config.toml`:**
   - Konfigurasi proyek lokal Supabase, `site_url`, dan `additional_redirect_urls = ["serena://login-callback", "serena://reset-password"]`.
4. **Jalankan & Verifikasi Migrasi di Supabase:**
   - Jalankan migrasi ke project Supabase (via Supabase CLI `supabase db push` atau SQL Editor).
   - Uji seluruh RLS policy dengan 2 akun user berbeda (pastikan User A tidak bisa membaca/mengubah tugas/kategori/profil User B, tidak bisa insert `user_achievements` manual, dan trigger achievement menyala saat tugas/fokus selesai).
5. **Sinkronkan Dokumentasi Database:**
   - Perbarui `serena/supabase/erd.mmd`, `DATABASE_SCHEMA.md`, `DATABASE_ERD.md`, `DATABASE_ERD.dbml`, dan render ulang `DATABASE_ERD.png` agar 100% akurat untuk lampiran Laporan Akhir Capstone.

**Kriteria Selesai Fase 1:**
- Seluruh migrasi berjalan bersih dari database kosong tanpa error.
- Supabase Security/Performance Advisor tidak melaporkan error kritikal.
- Bucket `avatars`, RPC `delete_my_account()`, dan auto-unlock achievement teruji.

---

### Fase 2 — Fondasi Core, Model, Repository, & Perbaikan Bug Kritis

**Tujuan:** Menambal seluruh celah keamanan, kehilangan data offline, bug timezone, dan merapikan lapisan data sebelum memoles/menambah layar.

1. **Sinkronkan Tema & Komponen Inti (`lib/core/`):**
   - `lib/core/theme/app_colors.dart`: Pastikan semua gradien & warna `serena-web` (§3.1) tersedia sebagai konstanta (termasuk `plannerHeroGradient`, `emeraldGradient`, `deadlineCardGradient`, `deadlineProgressGradient`).
   - `lib/core/theme/app_typography.dart`: Ganti `DM Serif Display` pada `pageTitle` menjadi `Playfair Display` agar 100% sesuai `serena-web`.
   - `lib/core/widgets/app_ui.dart`: Perbarui `SerenaBackground` agar memakai gradien `142°` + 5 ambient orbs + 5 sparkle dots sesuai `serena-web/assets/css/layout.css`.
   - `lib/core/widgets/app_pill_field.dart`: Perbaiki bug `obscure: true` yang membuang `suffix` — render `Row(mainAxisSize: MainAxisSize.min, children: [if (widget.suffix != null) widget.suffix!, eyeIconButton])`.
   - `lib/core/validators/validators.dart`: Lengkapi validator `required`, `email`, `password` (min 8), `confirmPassword`, `phone` (opsional, format Indonesia), dan gunakan di semua form (hapus validasi regex inline di page).
2. **Perbarui & Lengkapi Semua Model (`lib/models/`):**
   - `profile.dart`: Tambah `phone`, `dateOfBirth`, `university`, `major`, `nim`, `interests`, `isActive`, `deactivatedAt`, `passwordUpdatedAt` + `copyWith` + helper `initials` & `firstName`.
   - `task.dart`:
     - Perbaiki `fromJson` dengan `.toLocal()` pada `deadline`, `reminderAt`, `completedAt`, `scheduledStart`, `scheduledEnd`, `snoozedUntil`, `submittedAt`.
     - Tambah enum `TaskType` (`lecture`, `task`, `exam`, `project`, `other`) & `LocationChannel` (`room`, `lms`, `email`, `other`) beserta label bahasa Indonesia.
     - Ubah `TaskStatus.label` menjadi bahasa Indonesia konsisten (`Mendatang`, `Berlangsung`, `Selesai`, `Dibatalkan`).
     - Tambah field `courseName`, `lecturer`, `locationChannel`, `locationDetail`, `scheduledStart`, `scheduledEnd`, `snoozedUntil`, `submittedAt`, dan method `copyWith`.
   - `focus_session.dart`: Tambah `taskId`, `breakMinutes`, `soundscape`, `focusShieldEnabled`, `copyWith`.
   - `user_goal.dart`: Perbaiki format `target_date` di `toJson()` menjadi `YYYY-MM-DD`.
   - Buat model baru: `user_preferences.dart`, `app_notification.dart`, `achievement.dart` (`Achievement` & `UserAchievement`).
3. **Perbaiki & Lengkapi Semua Repository (`lib/repositories/`):**
   - `auth_repository.dart`: Tambah `resendVerificationEmail(String email)`, `verifyOtp(...)`, `updatePassword(String newPassword)`, `updateEmail(String newEmail)`, `signInWithGoogle()`, `deactivateAccount()`, `deleteAccount()` (panggil RPC `delete_my_account()`).
   - `profile_repository.dart`:
     - Gunakan `.upsert()` di `updateProfile` & `setOnboardingCompleted` agar aman bila baris profil belum ada.
     - Perbarui `cached_profile_$userId` di `GetStorage` setiap kali `updateProfile` berhasil; lempar/kembalikan error yang jelas (jangan ditelan diam-diam).
     - Tambah `uploadAvatar(String userId, File file)` → Supabase Storage bucket `avatars` → simpan `publicUrl` ke `profiles.avatar_url`.
     - Tambah `fetchPreferences(userId)` & `upsertPreferences(UserPreferences)`.
     - Tambah `fetchGoals(userId)`, `updateGoal(...)`, `deleteGoal(...)`.
   - `task_repository.dart`:
     - Implementasikan **pending offline sync queue** (`pending_task_ops_$userId` di `GetStorage`) sehingga tugas/edit/hapus offline di-flush ke Supabase sebelum `fetchTasks()` menimpa cache lokal.
     - Pastikan `createTask` & `updateTask` menyertakan seluruh field baru (`taskType`, `courseName`, `lecturer`, `locationChannel`, `locationDetail`, `categoryId`, `reminderAt`, `progress`, `snoozedUntil`, `submittedAt`).
   - `focus_repository.dart`:
     - Tambah cache lokal `GetStorage` + retry/error handling.
     - Tambah `fetchSessions(userId, {int? limit, DateTime? from, DateTime? to})` agar `StatsPage` bisa mengambil seluruh sesi 6 bulan terakhir tanpa terpotong `limit = 30`.
     - Tambah `deleteSession(String id)`.
   - Buat repository baru: `category_repository.dart`, `notification_repository.dart`, `achievement_repository.dart`.
4. **Perbaiki Bug Kritis di Controller & `main.dart`:**
   - `main.dart`:
     - Hapus `defaultUrl` & `defaultKey` hardcoded (baca dari `.env` + `--dart-define`, tampilkan layar konfigurasi error yang ramah jika keduanya kosong).
     - Jangan tulis `onboarding_seen = true` sebelum user melewati `LandingPage`.
     - Pada `ErrorWidget.builder`, arahkan "Muat Ulang" ke `Routes.main` hanya jika `auth.isLoggedIn.value`, jika tidak ke `Routes.login`.
   - `auth_controller.dart`:
     - **Hapus penyimpanan `pending_password` di `GetStorage`!** Gunakan verifikasi OTP 6 digit (`verifyOtp`) atau deep-link callback Supabase.
     - Pada `logout()`, reset seluruh state: `TaskController.clear()`, `FocusController.clear()`, `UserController.clear()`, `MainController.to.switchTab(0)`, `AuthController.bootLoggedIn = false`, `AuthController.bootOnboarded = false`, dan batalkan notifikasi lokal terjadwal jika perlu.
     - Tangani event `AuthChangeEvent.passwordRecovery` untuk mengarahkan user ke `Routes.resetPassword`.
   - `task_controller.dart`:
     - Dengarkan `ever(auth.user, ...)` agar `fetchTasks()` dipanggil otomatis saat user login dan dikosongkan saat logout (tidak lagi memakai `'local_user'` ke Supabase).
     - Perbaiki `setStatus()`: saat mengubah dari `completed` kembali ke `pending`/`inProgress`, reset `completedAt = null` dan `progress` bila 100.
     - Tambah method `updateProgress(Task, int)`, `snoozeTask(Task, DateTime)`, `confirmSubmission(Task)`.
   - `focus_controller.dart`:
     - Dengarkan `ever(auth.user, ...)` untuk auto-fetch sesi fokus saat login & clear saat logout.
     - Bungkus `_record()` dengan `try/catch` + simpan lokal bila offline.
     - Gunakan fallback `auth.authRepo.currentUserId` jika `auth.user.value` belum selesai dimuat.
   - Aktifkan & lengkapi `user_controller.dart` untuk mengelola `Profile`, `UserPreferences`, upload avatar, dan sinkronisasi ke `AuthController.user` sehingga nama/avatar di Home & Profil selalu sinkron real-time.

**Kriteria Selesai Fase 2:**
- 0 password plaintext di storage lokal; 0 fallback secret di `main.dart`.
- Login → data tugas & fokus langsung termuat; Logout → seluruh state bersih.
- Unit test seluruh model (`toJson`/`fromJson`/`.toLocal()`) dan `AppValidators` lulus 100%.

---

### Fase 3 — Penyempurnaan Autentikasi & Onboarding (Sesuai `serena-web`)

**Tujuan:** Menyelaraskan seluruh layar Auth dengan desain & interaksi `serena-web` (`pages/onboarding`, `login`, `register`, `forgot-password`, `google-auth`) serta Laporan BAB III Gambar 5–9.

1. **Splash & Onboarding (`splash_gate.dart`, `landing_page.dart`):**
   - Pindahkan penulisan `store.write('onboarding_seen', true)` ke saat user menekan `"Lewati"` atau menyelesaikan Swipe-to-Start Slider.
   - Jadikan teks `"Syarat & Privasi"` membuka bottom sheet ringkas Syarat Layanan & Kebijakan Privasi.
2. **Login (`login_page.dart`):**
   - Gunakan `AppValidators` terpusat dan state `_auth.isLoading` (hapus duplikasi `_isLoading` lokal).
   - Pastikan klik header brand mengarah ke `/landing` bila user ingin melihat ulang onboarding.
   - Implementasikan **Google Sign-In** (sesuai Laporan Gambar 7 & `serena-web/pages/google-auth`):
     - Konfigurasi OAuth Google di Supabase Dashboard + SHA-1 Android + `signInWithOAuth(OAuthProvider.google, redirectTo: 'serena://login-callback')` (atau `google_sign_in` native).
     - Jika OAuth belum dikonfigurasi di environment dev, tampilkan pesan status yang jelas dan teruji.
3. **Register 3-Step Flow (`register_page.dart` & `verify_page.dart`):**
   - **Step 1 (Form):** Perbaiki urutan & tampilan stepper 4 titik (`Langkah 1 dari 3`), pastikan ikon centang hijau `✓` tampil di field konfirmasi sandi (setelah bug `AppPillField` diperbaiki), gunakan validator minimal 8 karakter yang seragam dengan `_StrengthBar`, dan jadikan tautan Ketentuan Layanan / Kebijakan Privasi membuka modal sheet.
   - **Step 2 (Verifikasi 6-Box OTP — `verify_page.dart`):**
     - Redesign sesuai `serena-web/pages/register` Step 2: ikon amplop melayang, email dinamis, **6 kotak digit OTP (`44×52`)** dengan auto-focus maju/mundur + paste 6 digit sekaligus, countdown timer `00:48` (berjalan setiap detik), tombol **"Kirim Ulang Kode"** (panggil `authRepo.resendVerificationEmail`), dan tombol `"Verifikasi & Lanjutkan →"` (`verifyOtp(type: OtpType.signup)` sekaligus fallback cek klik link email).
   - **Step 3 (Verifikasi Berhasil):**
     - Gunakan aset `AppAssets.studyDesk` yang sudah ada di repo! Tampilkan ikon centang emerald (`popSuccess`), 3 pill (`Terverifikasi`, `Aman`, `Siap Digunakan`), dan tombol `"Lanjutkan →"` menuju `/onboarding`.
4. **Forgot Password 3-Step + Reset Password (`forgot_password_page.dart`, `reset_password_page.dart`):**
   - **Step 1:** Input email + pill `"PULIHKAN AKUN KAMU"` → kirim kode/link recovery Supabase.
   - **Step 2:** Halaman 6-box OTP recovery (`verifyOtp(type: OtpType.recovery)`) + countdown + kirim ulang.
   - **Step 3 (`reset_password_page.dart`):** Form Kata Sandi Baru + Konfirmasi + Password Strength Bar → panggil `authRepo.updatePassword(...)` → layar sukses `"Kata Sandi Diperbarui"` dengan `AppAssets.studyDesk` → kembali ke `/login`.
5. **Kenalan Dulu (`onboarding_page.dart`):**
   - Tambahkan 4–5 chip saran tujuan cepat (contoh: *"Selesaikan skripsi tepat waktu"*, *"Jaga IPK & fokus belajar"*, *"Kurangi begadang & prokrastinasi"*) yang mengisi field tujuan saat diketuk, serta input opsional Universitas & Jurusan agar halaman `Info Pribadi` langsung terisi sejak awal!

**Kriteria Selesai Fase 3:**
- Seluruh alur `Landing → Register → OTP/Verify → Onboarding → Main`, `Login → Main`, dan `Forgot Password → Recovery → Reset Password → Login` berjalan end-to-end dengan Supabase nyata.

---

### Fase 4 — Beranda (Home Dashboard) 100% Data Nyata

**Tujuan:** Menghilangkan 100% sisa data dummy di `HomePage` dan melengkapi seluruh interaksi yang ada di `serena-web/pages/home`.

1. **Perbarui `AppHeader` (`lib/core/widgets/app_header.dart`):**
   - Tampilkan foto profil asli (`NetworkImage(profile.avatarUrl)` dengan fallback inisial gradien peach-pink `YA`).
   - Jadikan `_NotifBell` tombol interaktif (`GestureDetector` / `InkWell`) menuju `Routes.notifications`, dengan titik merah unread yang **dinamis** dari `NotificationController.unreadCount > 0`.
2. **Focus Hero Card (`lib/features/home/home_page.dart`):**
   - Sinkronkan sapaan (`Selamat pagi/siang/sore/malam, <firstName> 👋`) berdasarkan jam lokal & `UserController.profile.value.firstName`.
   - Hubungkan Focus Hero Card sepenuhnya ke `FocusController`:
     - Saat idle: tampilkan status `"Siap fokus"` + `"25:00"` + tombol `"Mulai Fokus"` (menavigasi ke Tab 2 / mulai sesi).
     - Saat aktif/jeda: tampilkan dot hijau/amber berdenyut, countdown real-time (`tabularFigures`), animasi jam pasir berputar/berhenti sesuai state pause, tap jam pasir untuk efek spin + toast, dan tombol `"Jeda Fokus"` / `"Lanjutkan"`.
3. **Statistik Harian (`_StatsSection`):**
   - **Hapus seluruh fallback dummy** (`'3'`, `'2'`, `'1j 40m'`). Tampilkan angka asli (`0`, `0m`, `0`) secara jujur dari `TaskController` & `FocusController` (dengan shimmer/loading state saat sedang fetch).
   - Tap masing-masing dari 3 kartu (`Tugas tersisa`, `Waktu fokus`, `Selesai`) menavigasi ke `Routes.stats` sambil mengirim argumen metrik terpilih (`tasks`/`focus`/`done`).
4. **Tenggat Terdekat (`_DeadlineSection`):**
   - **Hapus fallback dummy `'Tugas Web Development'`.**
   - Ambil tugas belum selesai dengan deadline terdekat di masa depan (atau lewat hari ini).
   - Jika ada: tampilkan `DeadlineCard.fromTask(nearestTask)` dengan badge dinamis (`locationChannel` / `taskType`, bukan hardcoded `'LMS'`), tap → `Routes.plannerDetail`.
   - Jika tidak ada tugas mendatang: tampilkan empty state card lembut `"Tidak ada tenggat mendesak 🌿"` + tombol cepat `"+ Tambah Tugas"`.
   - Tombol `"Lihat semua"` mengarahkan ke Tab Planner langsung pada tab **`Batas Waktu`**.
5. **Agenda Hari Ini & Pull-to-Refresh:**
   - Bungkus `ListView` Home dengan `RefreshIndicator` yang memanggil `Future.wait([taskCtrl.fetchTasks(), focusCtrl.fetchSessions(), userCtrl.refreshProfile()])`.
   - Pada `Agenda Hari Ini`, tampilkan baik jadwal kuliah (`taskType == lecture`) maupun tugas hari ini, dan saat diketuk membuka `TaskDetailPage` dengan varian tampilan yang sesuai.

**Kriteria Selesai Fase 4:**
- Akun baru yang masih kosong menampilkan angka `0` dan empty state ramah (tidak ada satupun string dummy `'Yusup'`, `'Tugas Web Development'`, `'1j 40m'`).
- Membuat tugas baru atau menyelesaikan sesi fokus langsung memperbarui seluruh angka di Home.

---

### Fase 5 — Smart Planner & Task Management Lengkap (7 Subview `serena-web`)

**Tujuan:** Mengimplementasikan seluruh pengalaman Smart Planner dari `serena-web/components/planner-view/` & Laporan BAB III Gambar 11–12 tanpa menyisakan layar Material polos.

1. **Upgrade `PlannerPage` (`lib/features/planner/planner_page.dart`) — Dual Mode & 3 Segmented Tabs:**
   - **Hapus `FloatingActionButton` ganda**; pertahankan tombol `+` gradien `40×40` di kanan header (sesuai `serena-web`).
   - **Mode A — Kalender Bulanan (`month`, default):** Kartu kalender glassmorphic dengan navigasi bulan (`<` `>`), titik indikator warna per tanggal (biru = kuliah, oranye/merah = tugas/ujian, hijau = selesai), klik tanggal berpindah ke **Mode B (Mingguan)**.
   - **Mode B — Pekan Akademik (`week`):**
     - Banner gradien `plannerHeroGradient` (`● PEKAN AKADEMIK`, `"Atur Alur Belajarmu"`, tanggal dinamis, 2 kotak statistik glass interaktif: **`X Kelas`** → tab Lini Masa, **`Y Tugas`** → tab Tugas).
     - Strip 7 hari (`Min`–`Sab`) dengan pill gradien aktif + tautan `"Lihat Semua >"` untuk kembali ke Kalender Bulanan.
   - **3 Segmented Tabs (Rx state di `TaskController`):**
     - **Tab 1 — `Lini Masa`:** Dikelompokkan berdasarkan tanggal (`KAMIS, 8 MEI — HARI INI`, dst.) + bagian terpisah **`Tanpa Tenggat`** agar tugas tanpa deadline **tetap terlihat**!
     - **Tab 2 — `Batas Waktu`:** Kartu `Ringkasan Tugas` (Selesai vs Belum Selesai + tip Pomodoro, tap → `Routes.stats`), bagian `⚠️ MENDESAK — TENGGAT HARI INI` dengan tombol **`Konfirmasi`** (→ Flow A), `MINGGU INI`, dan `SELESAI`.
     - **Tab 3 — `Tugas`:** Kartu `Ringkasan Tugas`, bagian `MENDESAK` dengan 2 tombol aksi (**`Nanti`** → Flow B, **`Mulai Fokus`** → Flow C / Sesi Fokus dengan tugas terkait), `SEDANG BERLANGSUNG` dengan tombol **`Lanjutkan Fokus`**, dan `SELESAI`.
   - Tambahkan filter kategori (`TaskCategory`) & `RefreshIndicator`.
2. **Redesign Total `CreateTaskPage` & `EditTaskPage` (`lib/features/planner/create_task_page.dart`, `edit_task_page.dart`):**
   - Ganti 100% scaffolding Material polos dengan `SerenaBackground` + header `AppCircleButton` kembali + judul `"Tambahkan Tugas Baru"` / `"Edit Tugas"` + `AppCard` radius 24 berisi **7 grup input sesuai `serena-web`**:
     1. **NAMA TUGAS** (input pill/soft)
     2. **JENIS TUGAS** (selectable pills: `Kuliah`, `Tugas`, `Ujian`, `Proyek`, `Lainnya`)
     3. **PRIORITAS** (selectable pills berwarna: `🔴 Mendesak`, `🟠 Tinggi`, `🟡 Sedang`, `🟢 Rendah`)
     4. **MATA KULIAH & DOSEN** (2 kolom + dropdown/picker kategori `TaskCategory` + tombol `+ Tambah` kategori baru via sheet)
     5. **TANGGAL & JAM TENGGAT** (2 kolom: `showDatePicker` dengan `firstDate: DateTime(2020)` agar **tidak crash saat edit deadline lampau** + `showTimePicker`!)
     6. **PENGINGAT (REMINDER)** (switch + pilihan waktu: 30 mnt sebelum, 1 jam sebelum, 1 hari sebelum, atau kustom → langsung jadwalkan via `LocalNotificationService`)
     7. **LOKASI / PENGIRIMAN** (pills: `Ruang`, `LMS`, `Email`, `Lainnya` + input detail seperti `Room E12` atau `lms.university.ac.id`) + **CATATAN (OPSIONAL)**.
   - Khusus `EditTaskPage`: tambahkan kontrol ubah **Status** (`Mendatang`, `Berlangsung`, `Selesai`, `Dibatalkan`) dan **Slider Progres (0–100%)**.
   - Konfirmasi *"Perubahan belum disimpan, keluar?"* saat tombol back ditekan pada form yang kotor (sesuai `NAVIGATION_FLOW.md` §4 aturan #4).
3. **Sempurnakan `TaskDetailPage` (`lib/features/planner/task_detail_page.dart`):**
   - Bungkus body dalam `Obx` agar **selalu reaktif** setelah kembali dari `EditTaskPage`.
   - Dukung 2 tampilan otomatis berdasarkan `task.taskType`:
     - **Varian Detail Tugas (`task`/`exam`/`project`/`other`):** Kartu putih radius 28 sesuai `serena-web/components/detail-tugas` — header `DEADLINE MENDEKAT` + bel, badge prioritas & channel, **Countdown Urgency Box** (`#FFF1F2`, hitung mundur lokal real-time), grid 2 kolom (`Batas waktu` + `Pengumpulan`), **Slider Progres interaktif (0–100%)** yang langsung tersimpan ke `TaskController`, kartu `CATATAN`, tombol aksi (`Mulai Fokus`, `Konfirmasi Pengumpulan`, `Tunda`, `Edit`, `Hapus`).
     - **Varian Detail Jadwal Kuliah (`lecture`):** Sesuai `serena-web/components/detail-jadwal` — badge `KULIAH`, **Time Hero Box** (`09:00 – 11:00`, durasi), grid 2 kolom (`Ruang` + `Dosen`), kartu `Pengingat`, dan seksi **`Tugas terkait`** (daftar tugas dengan `courseName` sama yang bisa langsung diketuk!).
4. **Implementasikan Flow A — Konfirmasi Pengumpulan (`lib/features/planner/confirm_submission_page.dart`):**
   - Layar 1: Preview tugas, tujuan pengumpulan (LMS/Email/Ruang + Dosen), 3 checklist interaktif (*File sudah diperiksa*, *Format sesuai ketentuan*, *Sudah diunggah ke tujuan*), info callout biru, tombol `"✓ Konfirmasi Pengumpulan"` → memanggil `TaskController.confirmSubmission(task)` (`status = completed`, `progress = 100`, `submittedAt = now`).
   - Layar 2 (state sukses): Lingkaran centang gradien `72×72`, `"Pengumpulan terkonfirmasi"`, ringkasan tugas + badge hijau, tombol `"Kembali ke Jadwal"`.
5. **Implementasikan Flow B — Tunda Tugas / Snooze (`lib/features/planner/snooze_task_page.dart`):**
   - Layar 1: Preview tugas, grid 2×2 opsi (`30 menit lagi`, `1 jam lagi`, `Sore ini 16:00`, `Atur sendiri` via `showTimePicker`), kotak live preview pengingat ungu, catatan *"Tenggat waktu asli tidak berubah"*, tombol `"🔔 Simpan Pengingat"` → simpan `snoozedUntil` & `reminderAt` + jadwalkan notifikasi lokal nyata!
   - Layar 2 (state sukses): Lingkaran bel biru-indigo `72×72`, `"Penundaan tersimpan"`, kartu waktu pengingat baru, tombol `"Kembali ke Daftar Tugas"`.

**Kriteria Selesai Fase 5:**
- Seluruh 7 subview Planner dari `serena-web` tersedia, 100% memakai design system Serena (0 layar Material polos), dan tersimpan ke Supabase + offline cache.

---

### Fase 6 — Focus Zone, Soundscape, Focus Shield, & Focus Report

**Tujuan:** Menyelesaikan target **Minggu 8–9** di Laporan Capstone (`50% → 100%`) sekaligus menyatukan desain `#subViewSesiTugas` `serena-web` dengan fitur Laporan (Pomodoro, Deep Focus, Exam Mode, Soundscape, Focus Shield, Focus Report).

1. **Pilih Tugas Nyata untuk Sesi Fokus (`focus_page.dart` & `focus_timer_view.dart`):**
   - **Hapus tugas dummy hardcoded** (`'SISTEM BASIS DATA · DR. LIA'`, `'Tugas Database'`, `'Hari ini · 23:59 · LMS'`) dari `FocusTimerView`!
   - Tambahkan **Task Picker Bottom Sheet** (atau terima `Task` dari tombol `"Mulai Fokus"` di `PlannerPage` / `TaskDetailPage`) sehingga user dapat menautkan sesi fokus ke salah satu tugas aktifnya (`taskId`) atau memilih *"Fokus Umum (tanpa tugas)"*.
   - Jika user sudah memiliki sesi berjalan di mode lain dan mencoba memulai mode baru, tampilkan dialog konfirmasi sebelum menimpa sesi aktif.
2. **Timer Fokus + Fase Istirahat (Break) + Lifecycle Persistence (`focus_controller.dart` & `focus_timer_view.dart`):**
   - Fungsikan pemilih **Durasi Fokus** (`25`, `30`, `45`, `60` mnt + custom) & **Durasi Istirahat** (`5`, `10`, `15`, `20` mnt) dan simpan preferensinya ke `UserPreferences` (`user_preferences` + `GetStorage`).
   - Tambahkan state fase timer lengkap: `idle` → `focusing` → `paused` → `breakTime` → `completed`.
   - Saat waktu fokus habis (`00:00`): putar suara bel selesai, tampilkan notifikasi lokal, simpan `FocusSession` (`status: completed`, `taskId`, `breakMinutes`, `soundscape`, `focusShieldEnabled`), tampilkan **Dialog Ringkasan Sesi** dengan pilihan `"Mulai Istirahat (X mnt)"` atau `"Selesai & Lihat Laporan"`.
   - **Background / Killed Persistence:** Simpan `session_started_at`, `session_end_at`, `remaining_when_paused`, `mode`, `task_id` di `GetStorage`. Gunakan `WidgetsBindingObserver` (`didChangeAppLifecycleState`) untuk menghitung ulang sisa detik berdasarkan wall-clock (`endAt.difference(DateTime.now())`) saat app kembali dari background, dan jadwalkan notifikasi lokal tepat saat timer berakhir!
   - **Konfirmasi Back Saat Timer Berjalan (`NAVIGATION_FLOW.md` §3.4):** Bungkus `FocusTimerView` dengan `PopScope`; jika timer aktif, tampilkan dialog *"Batalkan sesi?"* — jika dibatalkan setelah >1 menit, simpan status `cancelled` dengan `actualMinutes` berjalan.
3. **Implementasi Fitur Soundscape (`lib/services/soundscape_service.dart`):**
   - Siapkan 4 aset audio loop ringan (`.mp3` / `.ogg`, ukuran kecil <300 KB per file) di `serena/assets/sounds/`:
     - `rain.mp3` (**Rain / Hujan**)
     - `forest.mp3` (**Forest / Hutan**)
     - `white_noise.mp3` (**White Noise**)
     - `ocean.mp3` (**Ocean / Ombak**)
   - Buat `SoundscapeService` (menggunakan `audioplayers` mode `ReleaseMode.loop`) dengan kontrol: pilih suara, matikan (`Off`), dan slider volume `0.0–1.0`.
   - Integrasikan **Soundscape Card / Bottom Sheet** di `FocusPage` & `FocusTimerView` dengan visual pill modern (ikon + nama + indikator equalizer aktif). Otomatis jeda audio saat sesi dijeda dan hentikan saat sesi selesai/batal.
4. **Implementasi Fitur Focus Shield (`lib/services/focus_shield_service.dart`):**
   - Tambahkan toggle **`Focus Shield`** di `FocusPage` & `FocusTimerView` (aktif otomatis di **Exam Mode**, opsional di Pomodoro/Deep Focus).
   - Fungsi konkret saat Focus Shield aktif:
     1. Mengaktifkan `WakelockPlus.enable()` agar layar tidak mati saat belajar.
     2. Mengaktifkan mode **Immersive Focus UI** (menyembunyikan gangguan visual & memblokir tombol kembali tidak sengaja via `PopScope` dengan konfirmasi khusus *"Focus Shield aktif — yakin keluar?"*).
     3. Mencatat jumlah kali user meninggalkan aplikasi (`AppLifecycleState.paused`) selama sesi berjalan sebagai **Focus Shield Distraction Counter**, lalu menampilkan pengingat lokal *"Focus Shield: kembali ke sesi fokusmu!"* dan menampilkan ringkasan skor fokus di akhir sesi.
     4. Menyediakan shortcut cepat ke pengaturan **Do Not Disturb (Jangan Ganggu)** Android bagi user yang ingin mematikan notifikasi OS.
5. **Redesign `FocusHistoryPage` → Laporan Fokus (`lib/features/focus/focus_history_page.dart`):**
   - Ganti total `ListTile` polos dengan `SerenaBackground`, header `AppCircleButton`, ringkasan metrik (Total Waktu Fokus, Jumlah Sesi Selesai, Rata-rata Durasi), **grafik tren fokus** (`fl_chart`, filter Harian / Mingguan / Bulanan sesuai Laporan Gambar 15), daftar sesi modern (`AppCard`) yang menampilkan badge mode, tugas terkait, status (`Selesai` hijau / `Dibatalkan` merah), durasi aktual vs rencana, catatan, pull-to-refresh, dan swipe/tombol hapus sesi.

**Kriteria Selesai Fase 6:**
- Tidak ada dummy task di timer; durasi fokus & istirahat bekerja penuh termasuk saat app ke background.
- 4 Soundscape berbunyi mulus & berhenti otomatis saat sesi selesai.
- Focus Shield aktif menjaga sesi, mencatat perpindahan aplikasi, dan Focus Report tampil modern dengan grafik data nyata.

---

### Fase 7 — Profil, Keamanan & Privasi, Progress & Analytics, Pencapaian, & Notifikasi

**Tujuan:** Menyelesaikan target **Minggu 10–11** di Laporan Capstone (`30% → 100%` Profil & `15% → 100%` Analytics) dan 100% menyamai 3 view + 6 bottom sheet `serena-web/components/profile-view/`.

1. **Hubungkan `ProfilePage` (`lib/features/profile/profile_page.dart`) ke Data Nyata:**
   - Hapus seluruh string hardcoded (`'Yusup Arief Fauzi'`, `'12'`, `'14j'`, `'12'`).
   - Baca reaktif via `Obx` dari:
     - `UserController.profile` (nama, email, `avatarUrl` / inisial dinamis)
     - `TaskController` (jumlah `Tugas selesai`)
     - `FocusController` (total `Waktu fokus` terformat, mis. `14j` / `45m`)
     - Kalkulasi **`Hari beruntun` (Streak)**: hitung jumlah hari berturut-turut hingga hari ini di mana user menyelesaikan ≥1 tugas atau ≥1 sesi fokus.
   - Aktifkan tombol kamera pada avatar untuk langsung upload foto (`image_picker` → validasi ≤5 MB → `ProfileRepository.uploadAvatar` → refresh avatar di Profil & Header Home).
   - Lengkapi daftar menu Pengaturan (mempertahankan estetika `AppCardRow` `serena-web`):
     1. **Pengaturan profil** → `Routes.editProfile`
     2. **Statistik produktivitas** → `Routes.stats` *(menghubungkan menu yang sebelumnya tersembunyi)*
     3. **Pencapaian & Badge** → `Routes.achievements` *(menghubungkan F7)*
     4. **Notifikasi & Pengingat** → Bottom sheet pengaturan pengingat (`user_preferences`)
     5. **Keamanan & privasi** → `Routes.settings`
   - Tombol `"Keluar dari akun"` → Sheet Konfirmasi Logout → `AuthController.logout()`.
2. **Hubungkan `EditProfilePage` (`lib/features/profile/edit_profile_page.dart`) ke Supabase:**
   - Isi seluruh controller (`_name`, `_email`, `_phone`, `_dob`, `_univ`, `_major`, `_nim`, `_interests`) dari `UserController.profile.value` (bukan hardcoded).
   - Aktifkan tombol `"Ganti foto"` & badge kamera (upload ke Supabase Storage `avatars` dengan loading indicator).
   - Gunakan `showDatePicker` untuk Tanggal Lahir dengan format lokal Indonesia (`dd MMMM yyyy`).
   - Pertahankan validasi inline (`AppValidators`) & chip `Minat & Vibes` (maks 12 chip, maks 20 karakter, cek duplikat, 4 warna pastel siklik).
   - Saat `"Simpan perubahan"` ditekan: simpan ke Supabase (`profiles`) + update cache lokal + sinkronkan ke `AuthController.user` sehingga nama & avatar di Home langsung berubah! (Bila email berubah, panggil `authRepo.updateEmail` dan informasikan konfirmasi email.)
3. **Hubungkan `SettingsPage` (`lib/features/profile/settings_page.dart`) + 6 Bottom Sheet ke Backend Nyata:**
   - Samakan rumus bobot skor keamanan dengan `serena-web`: **Kata sandi kuat (30) + Email terverifikasi (25) + Biometrik (30) + 2FA (15) = 100**, threshold aman `>= 85`.
   - Perbaiki teks sisa `"data wellbeingmu"` → `"data produktivitasmu"`.
   - Hubungkan seluruh 6 Bottom Sheet:
     - **Sheet A (Ubah kata sandi):** Validasi sandi lama (re-auth opsional / minimal tidak kosong), sandi baru ≥8 karakter & berbeda dari lama, konfirmasi cocok → panggil **`authRepo.updatePassword(newPass)`** + update `profiles.password_updated_at = now()` sehingga subtitle `"Terakhir diubah baru saja"` dinamis!
     - **Sheet B (Verifikasi dua langkah):** Persist status `two_factor_enabled` ke `user_preferences` (atau integrasikan Supabase MFA TOTP bila diaktifkan di dashboard).
     - **Sheet C (Login biometrik):** Cek ketersediaan biometrik perangkat (`local_auth` jika terpasang) dan persist `biometric_enabled` ke `user_preferences` + `flutter_secure_storage`.
     - **Sheet D (Sesi aktif):** Tampilkan info perangkat aktual saat ini (`Platform.operatingSystem` + sesi Supabase aktif) serta tombol `"Keluar dari perangkat lain"` (`Supa.client.auth.signOut(scope: SignOutScope.others)`).
     - **Sheet E (Nonaktifkan akun):** Konfirmasi → set `profiles.is_active = false, deactivated_at = now()` → `AuthController.logout()`.
     - **Sheet F (Hapus akun permanen):** Wajibkan user mengetik **`HAPUS`** (case-insensitive, sesuai `serena-web` Sheet E) untuk mengaktifkan tombol merah → panggil RPC **`delete_my_account()`** → `AuthController.logout()`.
4. **Sempurnakan `StatsPage` — Progress & Analytics (`lib/features/profile/stats_page.dart`):**
   - Panggil `focusCtrl.fetchSessions(limit: null, from: sixMonthsAgo)` & `taskCtrl.fetchTasks()` di `initState()` + tambahkan `RefreshIndicator`.
   - Perbaiki bug batas 30 sesi sehingga tab `Mingguan` & `Bulanan` menampilkan data historis akurat.
   - Ganti bar manual dengan **`fl_chart` (`BarChart`)** berdesain 100% identik `serena-web` (pill bars gradien ungu-biru `#A78BFA → #C4B5FD`, bar aktif kanan dengan `primaryGradient`, tooltip interaktif saat diketuk, animasi transisi mulus).
   - Buat **Insight Card dinamis** sesuai metrik terpilih (`Tugas tersisa`, `Waktu fokus`, `Selesai`) dan perbandingan persentase nyata terhadap periode sebelumnya (`▲`/`▼ X%`).
5. **Bangun `AchievementsPage` — Pencapaian F7 (`lib/features/profile/achievements_page.dart`):**
   - Ganti stub 8 baris dengan UI modern (`SerenaBackground`, header `AppCircleButton`, Hero ringkasan `X dari Y Pencapaian Terbuka` + progress bar gradien, grid/list kartu badge dengan status Terbuka berwarna + tanggal unlock vs Terkunci abu-abu + progress bar `progress/target`).
   - Buat `AchievementController` yang membaca `achievements` + `user_achievements` dari Supabase, dan menampilkan toast perayaan saat badge baru terbuka setelah menyelesaikan tugas/sesi fokus.
6. **Implementasikan `LocalNotificationService` & `NotificationsPage`:**
   - Buat `lib/services/notification_service.dart` menggunakan `flutter_local_notifications` + `timezone` + `permission_handler`:
     - Inisialisasi channel Android (`serena_reminders`, `serena_focus`).
     - Method: `requestPermission()`, `scheduleTaskReminder(Task)`, `cancelTaskReminder(String taskId)`, `scheduleFocusComplete(DateTime endAt, FocusMode)`, `cancelFocusNotification()`, `showInstantNotification(...)`.
     - Handler tap notifikasi → deep link ke `Get.toNamed<void>('/planner/detail/$taskId')` atau Tab Fokus (sesuai `NAVIGATION_FLOW.md` §3.5).
   - Buat `NotificationController` + `lib/features/notifications/notifications_page.dart`: daftar notifikasi dari tabel `notifications`, tandai sudah dibaca (`is_read = true`), tandai semua dibaca, tap item langsung navigasi ke `related_id`, serta empty state.

**Kriteria Selesai Fase 7:**
- 0 data hardcoded di Profil, Info Pribadi, Keamanan & Privasi, Statistik, maupun Pencapaian.
- Upload foto profil, simpan Info Pribadi, ubah kata sandi, hapus akun (ketik `HAPUS`), grafik `fl_chart`, pencapaian F7, dan notifikasi pengingat lokal berfungsi nyata end-to-end.

---

### Fase 8 — Pengujian Menyeluruh (Unit, Widget, & Integrasi — Target Minggu 12)

**Tujuan:** Memastikan seluruh fitur stabil, bebas regresi, dan terverifikasi otomatis maupun manual.

1. **Perbaiki Test Eksisting yang Rusak/Basi:**
   - Perbaiki `_FakeFocusRepo` di `test/home_agenda_test.dart` dan `test/main_shell_test.dart` (ganti `fetchRecentSessions` → `fetchSessions` sesuai kontrak `FocusRepository`).
   - Perbaiki `test/onboarding_smoke_test.dart` (hapus `LoginController()` mati, daftarkan `AuthController` dengan fake repo).
   - Perbaiki `test/task_local_storage_test.dart` (`await GetStorage.init()`).
   - Perbaiki `test/auth_navigation_test.dart` agar benar-benar memverifikasi transisi ke `/main` dan `onboardingDone == true`.
   - Perbarui `test/profile_design_smoke_test.dart` agar menguji `ProfilePage`, `EditProfilePage`, dan `SettingsPage` dengan mock/fake controller nyata.
2. **Tambahkan Unit Test Baru (`mocktail` + `flutter_test`):**
   - `test/models_test.dart`: serialisasi & konversi `.toLocal()` / `.toUtc()` pada `Profile`, `Task`, `FocusSession`, `UserGoal`, `Achievement`.
   - `test/validators_test.dart`: seluruh skenario `AppValidators` (email, sandi 8 char, konfirmasi, telepon, required).
   - `test/task_controller_test.dart`: CRUD, offline sync queue, `setStatus`, `updateProgress`, `snoozeTask`, `confirmSubmission`, dan tugas tanpa deadline.
   - `test/focus_controller_test.dart`: start/pause/resume/finish/cancel (>1 mnt vs <1 mnt), transisi fase istirahat, pemulihan timer dari timestamp background, dan graceful offline recording.
   - `test/auth_controller_test.dart`: login, register, logout membersihkan semua controller, dan `AuthMiddleware` redirect matrix.
   - `test/stats_calculator_test.dart`: perhitungan streak `Hari beruntun`, agregasi Harian/Mingguan/Bulanan, dan trend persentase.
3. **Tambahkan Widget Test Layar Utama:**
   - `PlannerPage` (switch Month ↔ Week, switch 3 tab, tugas tanpa deadline tampil).
   - `CreateTaskPage` & `EditTaskPage` (edit tugas deadline lampau tidak crash).
   - `TaskDetailPage` (reaktif saat tugas diedit), `ConfirmSubmissionPage`, `SnoozeTaskPage`.
   - `FocusPage` & `FocusTimerView` (pemilihan tugas nyata, kontrol timer, Focus Shield toggle).
   - `StatsPage` & `AchievementsPage`.
4. **Checklist Pengujian Manual (UAT di Perangkat Fisik Android — realme narzo 50A Prime / Emulator):**
   - Uji layar kecil `360×740`, standar `390×844`, dan layar besar/tablet (tidak ada `RenderFlex overflow`).
   - Uji skenario **Offline → Buat/Edit Tugas → Online → Sync**.
   - Uji skenario **Mulai Fokus → Minimize App 2 menit → Buka Kembali** (timer akurat & notifikasi muncul).
   - Uji **Soundscape** berbunyi & berhenti saat pause/finish.
   - Uji **Deep Link** konfirmasi email, reset password, dan tap notifikasi pengingat tugas.

**Kriteria Selesai Fase 8:**
- `flutter test` lulus 100% tanpa test yang di-skip atau fake method yang tidak sesuai kontrak.
- Seluruh checklist UAT perangkat fisik lulus tanpa crash/overflow.

---

### Fase 9 — Debugging, Optimasi, & Build Release APK (Target Minggu 13–14)

**Tujuan:** Mempersiapkan APK rilis yang stabil, aman, ringan, dan siap didemokan pada sidang Capstone.

1. **Quality Gate Kode:**
   - `flutter analyze` (pada `lib` dan `test`) → **0 errors, 0 warnings, 0 infos**.
   - `dart format --set-exit-if-changed lib test` → lulus.
   - `flutter test` → 100% pass.
   - Cek tidak ada `print()` / `debugPrint()` sensitif (token/password), tidak ada `TODO` tersisa di UI, tidak ada string dummy/hardcoded.
2. **Keamanan & Konfigurasi Release:**
   - Pastikan `.env` ada di `.gitignore` dan `.env.example` ter-commit dengan placeholder lengkap.
   - Pastikan `AndroidManifest.xml` memiliki `INTERNET`, deep link benar, label aplikasi `"Serena"`, dan ikon launcher ter-generate (`dart run flutter_launcher_icons`).
   - Konfigurasi `applicationId` final (ganti `com.example.serena` jika diperlukan, mis. `id.ac.usbypkp.serena` — sesuaikan juga dengan OAuth/deep link bila diubah).
   - Siapkan signing keystore (`key.properties` tidak di-commit) untuk release APK/AAB.
3. **Build & Smoke Test Release APK:**
   - Jalankan `flutter build apk --release` (dan opsional `--split-per-abi` untuk ukuran lebih kecil).
   - Install APK rilis di perangkat fisik Android (bukan debug mode!) dan verifikasi:
     - Koneksi Supabase berjalan (`INTERNET` permission berfungsi).
     - `.env` terbaca tanpa `FileNotFoundError`.
     - Seluruh aset SVG, font Google Fonts, ikon Lucide, dan audio Soundscape termuat sempurna.
     - Notifikasi lokal muncul tepat waktu & deep link tap berfungsi.
4. **Finalisasi Laporan Capstone:**
   - Ambil screenshot final dari aplikasi Android untuk menggantikan/melengkapi Bab III Laporan.
   - Perbarui Tabel 3 (Status Pengembangan 100%) dan BAB IV (Realisasi vs Rencana) pada dokumen laporan.

---

## 6. Pemetaan Jadwal (Minggu 8–14) & Pembagian Kerja Paralel

Mengacu pada jadwal 14 minggu di `Laporan_Capstone_Project_Kelompok_3_revisi_3.1.docx` (Minggu 1–7 sudah selesai):

| Minggu | Target Utama | Fase yang Dikerjakan | Output Terukur |
|---|---|---|---|
| **Minggu 8** | Stabilisasi, Backend Final, Fondasi Bugfix, & Mulai Focus Zone | **Fase 0**, **Fase 1**, **Fase 2**, awal **Fase 6** | Merge bersih, `material_ui` aktif, migrasi SQL v2 terpasang, semua bug kritis tertutup, timer + fase istirahat berjalan. |
| **Minggu 9** | Focus Zone Lengkap (Soundscape, Focus Shield, Focus Report) & Penyempurnaan Auth/Home | Akhir **Fase 6**, **Fase 3**, **Fase 4** | Soundscape 4 suara aktif, Focus Shield berjalan, Focus Report ber-grafik, Auth 3-step OTP/Recovery & Home 100% data nyata. |
| **Minggu 10** | Smart Planner 7 Subview & Profil + Keamanan Backend | **Fase 5**, awal **Fase 7** (Profil & Info Pribadi + Upload Avatar) | Planner dual-mode + 3 tab + Flow A/B/C + Create/Edit modern; Profil & Info Pribadi persist ke Supabase. |
| **Minggu 11** | Keamanan & Privasi, Progress & Analytics, Pencapaian F7, & Notifikasi Lokal | Akhir **Fase 7** | 6 Bottom Sheet keamanan terhubung backend, `StatsPage` `fl_chart` akurat, `AchievementsPage` auto-unlock, `LocalNotificationService` + Notification Center aktif. |
| **Minggu 12** | Integrasi & Pengujian Menyeluruh | **Fase 8** | Seluruh unit test & widget test lulus 100%, UAT perangkat fisik selesai. |
| **Minggu 13** | Debugging & Penyempurnaan UX/Performa | Awal **Fase 9** | 0 bug blocker, 0 overflow di `360×740` & `390×844`, `flutter analyze` 0 issues. |
| **Minggu 14** | Finalisasi, Release APK, & Pembaruan Laporan | Akhir **Fase 9** | `app-release.apk` teruji di HP fisik, screenshot & Bab III–IV Laporan lengkap. |

### Saran Pembagian Jalur Kerja Paralel (Agar Tidak Bentrok File)

| Jalur (Track) | Kepemilikan Folder/File | Tanggung Jawab Utama |
|---|---|---|
| **Track A — Backend & Infrastruktur** | `serena/supabase/`, `lib/models/`, `lib/repositories/`, `android/` | Fase 0, Fase 1 (migrasi SQL, RLS, Storage, RPC), Fase 2 (repositori & offline sync queue), Fase 9 (signing & release APK). |
| **Track B — Design System, Auth, & Home** | `lib/core/theme/`, `lib/core/widgets/`, `lib/features/auth/`, `lib/features/home/` | Sinkron token `serena-web`, perbaikan `AppPillField`/`AppHeader`, Auth 3-step OTP & Reset Password, Home 100% data nyata. |
| **Track C — Smart Planner & Notifikasi** | `lib/features/planner/`, `lib/controllers/task_controller.dart`, `lib/services/notification_service.dart`, `lib/features/notifications/` | Planner dual-mode & 3 tab, redesign Create/Edit/Detail (Tugas & Kuliah), Flow A Konfirmasi, Flow B Snooze, Notifikasi lokal & Notification Center. |
| **Track D — Focus Zone, Soundscape, & Shield** | `lib/features/focus/`, `lib/widgets/focus_timer_view.dart`, `lib/controllers/focus_controller.dart`, `lib/services/soundscape_service.dart`, `lib/services/focus_shield_service.dart` | Task-linked Focus Timer, fase istirahat, persistence background, 4 audio Soundscape, Focus Shield, Focus Report (`fl_chart`). |
| **Track E — Profil, Keamanan, Analytics, & Badges** | `lib/features/profile/`, `lib/controllers/user_controller.dart`, `lib/controllers/achievement_controller.dart` | Profile Main nyata, Edit Profile + Avatar upload, Settings + 6 Bottom Sheet nyata, `StatsPage` (`fl_chart` + streak), `AchievementsPage` (F7). |
| **Track F — QA, Testing, & Dokumentasi** | `serena/test/`, `DATABASE_SCHEMA.md`, `DATABASE_ERD.md`, Laporan Capstone | Perbaikan & penambahan unit/widget test (`mocktail`), UAT perangkat fisik, pelaporan bug, sinkronisasi dokumentasi & laporan. |

---

## 7. Risiko Teknis, Guardrails Pengembangan, & Checklist Rilis

### 7.1 Risiko Teknis & Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| **Konflik `GetMaterialApp` vs `material_ui` (Flutter 3.50)** | Error tipe `ThemeData` atau crash `No MaterialLocalizations found` di runtime/test. | Selalu bungkus `GetMaterialApp.builder` dengan `Localizations.override` + `material_ui.Theme` + `material_ui.ScaffoldMessenger` (termasuk di helper test). |
| **Android AGP 9.3.1 membuang `.env`** | `FileNotFoundError` saat `dotenv.load()`. | Pertahankan `androidResources.ignoreAssetsPattern` tanpa `.*` di `android/app/build.gradle.kts`, dan verifikasi `mergeReleaseAssets/flutter_assets/.env` sebelum rilis. |
| **Path Workspace Ber-spasi (`Capstone Kel.3`)** | Build hook native (`objective_c` / `path_provider_foundation` ≥2.6.0) bisa gagal. | Pertahankan `dependency_overrides: path_provider_foundation: 2.5.1` di `pubspec.yaml` sampai upstream memperbaiki bug path ber-spasi. |
| **Timer Fokus Berhenti di Background Android** | Sisa waktu melenceng atau sesi hilang saat layar mati/pindah aplikasi. | Jangan bergantung hanya pada `Timer.periodic` decrement — simpan `endAt` timestamp di `GetStorage` dan hitung ulang dari `DateTime.now()` saat `resumed` + jadwalkan notifikasi lokal. |
| **Data Offline Tertimpa Saat Online** | Tugas yang dibuat offline hilang ketika `fetchTasks()` dijalankan. | Gunakan *pending sync queue* di `TaskRepository` yang mem-push operasi lokal lebih dulu sebelum menarik state terbaru dari Supabase. |
| **Android 17+ Large Screen (`>= 600dp`)** | Orientasi tidak bisa dikunci di layar lebar (`FLUTTER3.30.-3.350.md` §4.11.4). | Gunakan `LayoutBuilder` / `ConstrainedBox(maxWidth: 480)` berpusat atau grid responsif pada layar lebar agar tampilan tetap proporsional. |

### 7.2 Guardrails Wajib untuk Setiap PR / Iterasi (Mengacu `SERENA_TECH_STACK.md` §20–21)

1. **Jangan panggil `Supa.client` langsung dari widget** — selalu lewat `Controller` → `Repository`.
2. **Jangan panggil `Get.put` di dalam widget** — seluruh DI lewat `Bindings`.
3. **Jangan hardcode hex warna / teks dummy / secret** di halaman; gunakan `AppColors`, `AppTypography`, `AppUi`, dan `.env`.
4. **Setiap fitur baru wajib punya 4 state UI:** `Loading`, `Data`, `Empty`, dan `Error` (dengan tombol coba lagi).
5. **Setiap perubahan wajib lulus Quality Gate:**
   ```bash
   flutter analyze lib test
   dart format --set-exit-if-changed lib test
   flutter test
   ```

### 7.3 Definition of Done (Checklist Siap Sidang Capstone)

- [ ] 0 git conflict, 0 dead files, 0 `package:flutter/material.dart` deprecated warnings.
- [ ] Seluruh migrasi Supabase berjalan bersih dari nol, RLS terverifikasi, bucket `avatars` & RPC `delete_my_account` aktif.
- [ ] Seluruh layar Auth (Splash, Onboarding, Login, Register 3-step + OTP, Forgot + Reset Password, Kenalan Dulu) berjalan end-to-end.
- [ ] Beranda menampilkan 100% data nyata (0 angka/tugas dummy), Focus Hero Card & jam pasir sinkron dengan timer.
- [ ] Smart Planner memiliki 7 subview lengkap sesuai `serena-web` (Month/Week, 3 Tab, Form 7-field, Detail Tugas & Kuliah, Konfirmasi Pengumpulan, Tunda Tugas, Sesi Tugas) tanpa layar Material polos.
- [ ] Focus Zone mendukung Pomodoro, Deep Focus, Exam Mode, pilihan tugas nyata, fase istirahat, 4 Soundscape audio, Focus Shield, dan Focus Report ber-grafik.
- [ ] Profil, Info Pribadi (+ upload avatar), Keamanan & Privasi (+ 6 Bottom Sheet nyata), Statistik (`fl_chart`), Pencapaian (F7), dan Notifikasi Lokal berfungsi 100%.
- [ ] `flutter analyze` → `No issues found!`, `flutter test` → 100% passed.
- [ ] `flutter build apk --release` berhasil dan lolos UAT penuh di perangkat fisik Android.
