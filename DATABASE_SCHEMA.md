# Serena — Database Schema (Supabase / PostgreSQL)

> Pasangan dari `DATABASE_ERD.md`. Sumber kebenaran migrasi di `serena/supabase/migrations/`.
> Prasyarat: extension `pgcrypto` untuk `gen_random_uuid()`.

## 0. Setup & Enums

```sql
create extension if not exists "pgcrypto";

-- Enums
create type task_priority as enum ('low','medium','high','urgent');
create type task_status as enum ('pending','in_progress','completed','cancelled');
create type task_type as enum ('lecture','task','exam','project','other');
create type location_channel as enum ('room','lms','email','other');
create type focus_mode as enum ('pomodoro','deep_focus','exam_mode');
create type focus_status as enum ('active','paused','completed','cancelled');
create type notification_type as enum ('task','deadline','focus_break');

-- Trigger updated_at (search_path hardened)
create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;
```

## 1. profiles

- Kolom: `id (uuid PK -> auth.users)`, `email`, `full_name`, `avatar_url`, `phone`, `date_of_birth`, `university`, `major`, `nim`, `interests (text[])`, `onboarding_completed`, `is_active`, `deactivated_at`, `password_updated_at`, `created_at`, `updated_at`.
- RLS: `SELECT`, `INSERT`, `UPDATE` milik `(select auth.uid()) = id` (tanpa self-delete).
- Triggers: `on_auth_user_created` (`handle_new_user`), `on_auth_user_updated` (`handle_auth_user_updated`), `trg_profiles_updated`.

## 2. user_preferences

- Kolom: `user_id (uuid PK -> auth.users)`, `biometric_enabled`, `two_factor_enabled`, `task_reminder_enabled`, `focus_break_reminder_enabled`, `default_focus_minutes`, `default_break_minutes`, `default_soundscape`, `focus_shield_default`, `updated_at`.
- RLS: `ALL` milik `(select auth.uid()) = user_id`.

## 3. user_goals

- Kolom: `id (uuid PK)`, `user_id (uuid FK)`, `title`, `description`, `target_date`, `is_completed`, `created_at`, `updated_at`.
- RLS: `ALL` milik `(select auth.uid()) = user_id`; trigger `trg_user_goals_updated`.

## 4. task_categories

- Kolom: `id (uuid PK)`, `user_id (uuid FK)`, `name`, `color`, `icon`, `created_at`.
- Index unik: `uq_task_categories_user_lower_name (user_id, lower(name))`.
- RLS: `ALL` milik `(select auth.uid()) = user_id`.

## 5. tasks

- Kolom: `id (uuid PK)`, `user_id (uuid FK)`, `category_id (uuid FK)`, `title`, `description`, `task_type`, `course_name`, `lecturer`, `location_channel`, `location_detail`, `scheduled_start`, `scheduled_end`, `deadline`, `priority`, `status`, `progress (0..100)`, `reminder_at`, `snoozed_until`, `submitted_at`, `completed_at`, `created_at`, `updated_at`.
- Indexes: `(user_id, deadline)`, `(user_id, status)`, `(category_id)`, `(user_id, created_at desc)`, `(user_id, completed_at)`.
- RLS: `ALL` milik `(select auth.uid()) = user_id` dan `category_id` harus null atau milik user yang sama.
- Triggers: `trg_tasks_updated`, `trg_eval_task_achievements`.

## 6. focus_sessions

- Kolom: `id (uuid PK)`, `user_id (uuid FK)`, `task_id (uuid FK -> tasks)`, `mode`, `planned_minutes (> 0)`, `actual_minutes (>= 0)`, `break_minutes (>= 0)`, `soundscape`, `focus_shield_enabled`, `started_at`, `ended_at (>= started_at)`, `status`, `note`.
- Indexes: `(user_id, started_at desc)`, `(task_id)`.
- RLS: `ALL` milik `(select auth.uid()) = user_id`.
- Trigger: `trg_eval_focus_achievements`.

## 7. notifications

- Kolom: `id (uuid PK)`, `user_id (uuid FK)`, `type`, `title`, `body`, `scheduled_for`, `is_read`, `related_id`, `created_at`.
- Indexes: `(user_id, scheduled_for)`, partial unread `(user_id) where is_read = false`.
- RLS: `ALL` milik `(select auth.uid()) = user_id`.

## 8. achievements & user_achievements

- `achievements`: `id`, `code (unique)`, `title`, `description`, `icon`, `criteria (jsonb)`.
- `user_achievements`: `(user_id, achievement_id) PK`, `progress (>= 0)`, `unlocked_at`.
- RLS: client `authenticated` hanya `SELECT` pada `achievements` dan `user_achievements` miliknya; unlock otomatis dilakukan oleh trigger `SECURITY DEFINER`.
- Seed 8 badge: `first_task`, `task_10`, `task_25`, `focus_1`, `focus_3`, `focus_10`, `focus_hour_5`, `streak_7`.

## 9. Storage & RPC

- **Storage Bucket `avatars`**: `public = true`, limit `5 MB`, MIME `image/jpeg`, `image/png`, `image/webp`. RLS `storage.objects` membatasi write/delete pada folder `auth.uid()/*`.
- **RPC `public.delete_my_account()`** (`SECURITY DEFINER`): menghapus akun `auth.uid()` di `auth.users` dan men-cascade seluruh data terkait.
