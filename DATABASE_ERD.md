# Serena — Database ERD

> Status: Aktif — 9 tabel `public` (`profiles`, `user_preferences`, `user_goals`, `task_categories`, `tasks`, `focus_sessions`, `notifications`, `achievements`, `user_achievements`) + Storage bucket `avatars` + RPC `delete_my_account()`.
> DB: PostgreSQL (Supabase) | Auth: Supabase Auth (`auth.users`)

## 1. Aturan Global

1. Semua tabel user-data punya `user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE` (atau `id`/`user_id` PK ke `auth.users`).
2. Waktu simpan UTC (`timestamptz`), tampilkan waktu lokal via `.toLocal()` & `intl`.
3. RLS aktif di semua tabel memakai `(select auth.uid())`.
4. `user_achievements` hanya `SELECT` di client; update dilakukan otomatis via trigger `SECURITY DEFINER`.

## 2. ERD (Mermaid)

```mermaid
erDiagram
    AUTH_USERS ||--o| PROFILES : has
    AUTH_USERS ||--o| USER_PREFERENCES : configures
    PROFILES ||--o{ USER_GOALS : owns
    PROFILES ||--o{ TASK_CATEGORIES : owns
    PROFILES ||--o{ TASKS : owns
    TASK_CATEGORIES ||--o{ TASKS : groups
    TASKS ||--o{ FOCUS_SESSIONS : links
    PROFILES ||--o{ FOCUS_SESSIONS : owns
    PROFILES ||--o{ NOTIFICATIONS : owns
    PROFILES ||--o{ USER_ACHIEVEMENTS : unlocks
    ACHIEVEMENTS ||--o{ USER_ACHIEVEMENTS : grants
```

Sumber lengkap diagram ada di `serena/supabase/erd.mmd` dan `DATABASE_ERD.dbml`.

## 3. Relasi per Fitur

- **Profil & Keamanan:** `auth.users` 1:1 `profiles` & `user_preferences`; avatar disimpan di bucket Storage `avatars/{uid}/...`; hapus akun via `delete_my_account()`.
- **Planner:** `task_categories` → `tasks` (termasuk `task_type` kuliah/tugas/ujian/proyek & jadwal/lokasi/snooze).
- **Focus Zone:** `tasks` → `focus_sessions` (opsional `task_id`, plus `break_minutes`, `soundscape`, `focus_shield_enabled`).
- **Notifikasi:** `notifications` dengan partial index `WHERE is_read = false`.
- **Pencapaian:** `achievements` (8 badge) + `user_achievements` yang dievaluasi otomatis oleh trigger `trg_eval_task_achievements` & `trg_eval_focus_achievements`.

## 4. Enums (Postgres)

```text
task_priority: low | medium | high | urgent
task_status: pending | in_progress | completed | cancelled
task_type: lecture | task | exam | project | other
location_channel: room | lms | email | other
focus_mode: pomodoro | deep_focus | exam_mode
focus_status: active | paused | completed | cancelled
notification_type: task | deadline | focus_break
```
