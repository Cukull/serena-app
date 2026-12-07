-- ============================================================
-- Serena v2 — Schema Hardening, Feature Columns, Storage, RPC & Achievements
-- ============================================================

-- 1. New Enums ------------------------------------------------
do $$
begin
  create type public.task_type as enum ('lecture', 'task', 'exam', 'project', 'other');
exception
  when duplicate_object then null;
end $$;

do $$
begin
  create type public.location_channel as enum ('room', 'lms', 'email', 'other');
exception
  when duplicate_object then null;
end $$;

-- 2. Extend public.profiles -----------------------------------
alter table public.profiles
  add column if not exists phone text,
  add column if not exists date_of_birth date,
  add column if not exists university text,
  add column if not exists major text,
  add column if not exists nim text,
  add column if not exists interests text[] not null default '{}',
  add column if not exists is_active boolean not null default true,
  add column if not exists deactivated_at timestamptz,
  add column if not exists password_updated_at timestamptz;

-- 3. Extend public.tasks --------------------------------------
alter table public.tasks
  add column if not exists task_type public.task_type not null default 'task',
  add column if not exists course_name text,
  add column if not exists lecturer text,
  add column if not exists location_channel public.location_channel,
  add column if not exists location_detail text,
  add column if not exists scheduled_start timestamptz,
  add column if not exists scheduled_end timestamptz,
  add column if not exists snoozed_until timestamptz,
  add column if not exists submitted_at timestamptz;

-- 4. Extend public.focus_sessions -----------------------------
alter table public.focus_sessions
  add column if not exists task_id uuid references public.tasks(id) on delete set null,
  add column if not exists break_minutes int not null default 5 check (break_minutes >= 0),
  add column if not exists soundscape text,
  add column if not exists focus_shield_enabled boolean not null default false;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'chk_focus_actual_nonneg'
  ) then
    alter table public.focus_sessions
      add constraint chk_focus_actual_nonneg
      check (actual_minutes is null or actual_minutes >= 0);
  end if;

  if not exists (
    select 1 from pg_constraint where conname = 'chk_focus_ended_after_start'
  ) then
    alter table public.focus_sessions
      add constraint chk_focus_ended_after_start
      check (ended_at is null or ended_at >= started_at);
  end if;
end $$;

-- 5. Create public.user_preferences ---------------------------
create table if not exists public.user_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  biometric_enabled boolean not null default false,
  two_factor_enabled boolean not null default false,
  task_reminder_enabled boolean not null default true,
  focus_break_reminder_enabled boolean not null default true,
  default_focus_minutes int not null default 25 check (default_focus_minutes > 0),
  default_break_minutes int not null default 5 check (default_break_minutes >= 0),
  default_soundscape text,
  focus_shield_default boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.user_preferences enable row level security;
grant select, insert, update, delete on table public.user_preferences to authenticated;
grant all on table public.user_preferences to service_role;

-- 6. Triggers & Functions (search_path hardened) --------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_user_goals_updated on public.user_goals;
create trigger trg_user_goals_updated
  before update on public.user_goals
  for each row execute function public.set_updated_at();

drop trigger if exists trg_tasks_updated on public.tasks;
create trigger trg_tasks_updated
  before update on public.tasks
  for each row execute function public.set_updated_at();

drop trigger if exists trg_user_preferences_updated on public.user_preferences;
create trigger trg_user_preferences_updated
  before update on public.user_preferences
  for each row execute function public.set_updated_at();

-- Sync auth.users email & avatar_url updates to public.profiles
create or replace function public.handle_auth_user_updated()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles
  set
    email = coalesce(new.email, email),
    avatar_url = coalesce(new.raw_user_meta_data->>'avatar_url', avatar_url)
  where id = new.id;
  return new;
end;
$$;

drop trigger if exists on_auth_user_updated on auth.users;
create trigger on_auth_user_updated
  after update of email, raw_user_meta_data on auth.users
  for each row execute function public.handle_auth_user_updated();

-- Achievement evaluator for tasks
create or replace function public.eval_task_achievements()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  completed_count int;
  rec record;
begin
  if new.status <> 'completed' then
    return new;
  end if;

  select count(*) into completed_count
  from public.tasks
  where user_id = new.user_id and status = 'completed';

  for rec in
    select id, code, (criteria->>'target')::int as target
    from public.achievements
    where code in ('first_task', 'task_10', 'task_25')
  loop
    if rec.target is not null and rec.target > 0 then
      insert into public.user_achievements (user_id, achievement_id, progress, unlocked_at)
      values (
        new.user_id,
        rec.id,
        least(completed_count, rec.target),
        case when completed_count >= rec.target then now() else null end
      )
      on conflict (user_id, achievement_id) do update
      set
        progress = greatest(public.user_achievements.progress, excluded.progress),
        unlocked_at = coalesce(public.user_achievements.unlocked_at, excluded.unlocked_at);
    end if;
  end loop;

  return new;
end;
$$;

drop trigger if exists trg_eval_task_achievements on public.tasks;
create trigger trg_eval_task_achievements
  after insert or update of status on public.tasks
  for each row execute function public.eval_task_achievements();

-- Achievement evaluator for focus sessions
create or replace function public.eval_focus_achievements()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  session_count int;
  total_minutes int;
  rec record;
  curr_val int;
begin
  if new.status <> 'completed' then
    return new;
  end if;

  select count(*), coalesce(sum(coalesce(actual_minutes, planned_minutes)), 0)
  into session_count, total_minutes
  from public.focus_sessions
  where user_id = new.user_id and status = 'completed';

  for rec in
    select id, code, (criteria->>'target')::int as target
    from public.achievements
    where code in ('focus_1', 'focus_3', 'focus_10', 'focus_hour_5')
  loop
    if rec.target is not null and rec.target > 0 then
      curr_val := case
        when rec.code = 'focus_hour_5' then total_minutes
        else session_count
      end;

      insert into public.user_achievements (user_id, achievement_id, progress, unlocked_at)
      values (
        new.user_id,
        rec.id,
        least(curr_val, rec.target),
        case when curr_val >= rec.target then now() else null end
      )
      on conflict (user_id, achievement_id) do update
      set
        progress = greatest(public.user_achievements.progress, excluded.progress),
        unlocked_at = coalesce(public.user_achievements.unlocked_at, excluded.unlocked_at);
    end if;
  end loop;

  return new;
end;
$$;

drop trigger if exists trg_eval_focus_achievements on public.focus_sessions;
create trigger trg_eval_focus_achievements
  after insert or update of status on public.focus_sessions
  for each row execute function public.eval_focus_achievements();

-- RPC: Delete current authenticated user account cleanly
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid;
begin
  uid := auth.uid();
  if uid is null then
    raise exception 'Not authenticated';
  end if;

  delete from auth.users where id = uid;
end;
$$;

revoke all on function public.delete_my_account() from public;
grant execute on function public.delete_my_account() to authenticated;

-- 7. Harden RLS Policies using (select auth.uid()) -----------
drop policy if exists "profiles_owner" on public.profiles;
drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;

create policy "profiles_select_own" on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

create policy "profiles_insert_own" on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id);

create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "user_goals_owner" on public.user_goals;
create policy "user_goals_owner" on public.user_goals
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "task_categories_owner" on public.task_categories;
create policy "task_categories_owner" on public.task_categories
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "tasks_owner" on public.tasks;
create policy "tasks_owner" on public.tasks
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and (
      category_id is null
      or exists (
        select 1 from public.task_categories c
        where c.id = category_id and c.user_id = (select auth.uid())
      )
    )
  );

drop policy if exists "focus_owner" on public.focus_sessions;
create policy "focus_owner" on public.focus_sessions
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "notifications_owner" on public.notifications;
create policy "notifications_owner" on public.notifications
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_preferences_owner" on public.user_preferences;
create policy "user_preferences_owner" on public.user_preferences
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "user_achievements_owner" on public.user_achievements;
drop policy if exists "user_achievements_select_own" on public.user_achievements;
create policy "user_achievements_select_own" on public.user_achievements
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "achievements_read" on public.achievements;
create policy "achievements_read" on public.achievements
  for select to authenticated
  using (true);

-- 8. Additional Indexes & Constraints -------------------------
create unique index if not exists uq_task_categories_user_lower_name
  on public.task_categories(user_id, lower(name));

create index if not exists idx_tasks_category on public.tasks(category_id);
create index if not exists idx_tasks_user_created on public.tasks(user_id, created_at desc);
create index if not exists idx_tasks_user_completed on public.tasks(user_id, completed_at);
create index if not exists idx_focus_task on public.focus_sessions(task_id);
create index if not exists idx_notifications_unread
  on public.notifications(user_id) where is_read = false;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'chk_user_achievements_progress_nonneg'
  ) then
    alter table public.user_achievements
      add constraint chk_user_achievements_progress_nonneg
      check (progress >= 0);
  end if;
end $$;

-- 9. Storage Bucket `avatars` + RLS ---------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "avatars_public_read" on storage.objects;
drop policy if exists "avatars_owner_insert" on storage.objects;
drop policy if exists "avatars_owner_update" on storage.objects;
drop policy if exists "avatars_owner_delete" on storage.objects;

create policy "avatars_public_read" on storage.objects
  for select
  using (bucket_id = 'avatars');

create policy "avatars_owner_insert" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "avatars_owner_update" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "avatars_owner_delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- 10. Seed Achievements (8 badges with icon & criteria) -------
insert into public.achievements (code, title, description, icon, criteria) values
  ('first_task', 'Langkah Pertama', 'Selesaikan 1 tugas pertamamu', 'check-circle', '{"type":"task_completed","target":1}'::jsonb),
  ('task_10', 'Produktif!', 'Selesaikan 10 tugas', 'list-checks', '{"type":"task_completed","target":10}'::jsonb),
  ('task_25', 'Master Tugas', 'Selesaikan 25 tugas', 'award', '{"type":"task_completed","target":25}'::jsonb),
  ('focus_1', 'Mulai Fokus', 'Selesaikan 1 sesi fokus pertamamu', 'timer', '{"type":"focus_completed","target":1}'::jsonb),
  ('focus_3', 'Fokus 3x', 'Selesaikan 3 sesi fokus', 'flame', '{"type":"focus_completed","target":3}'::jsonb),
  ('focus_10', 'Konsisten Fokus', 'Selesaikan 10 sesi fokus', 'zap', '{"type":"focus_completed","target":10}'::jsonb),
  ('focus_hour_5', '5 Jam Fokus', 'Kumpulkan total 300 menit waktu fokus', 'clock', '{"type":"focus_minutes","target":300}'::jsonb),
  ('streak_7', 'Streak 7 Hari', 'Jaga konsistensi belajar 7 hari berturut-turut', 'trophy', '{"type":"streak_days","target":7}'::jsonb)
on conflict (code) do update
set
  title = excluded.title,
  description = excluded.description,
  icon = excluded.icon,
  criteria = excluded.criteria;
