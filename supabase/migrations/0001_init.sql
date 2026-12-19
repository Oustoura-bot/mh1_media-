-- BeFahm: الحساب والتقدم على Supabase.
--
-- المبدأ: كل مستخدم كيوصل غير لصفوفو. RLS مفعّل على كل جدول، والوصول
-- كيتحدد بـ auth.uid()، ماشي بمعرّف كيجي من العميل.
-- التطبيق كيستعمل غير الـanon key. الـservice_role كيبقى للسيرفر/الهجرات فقط.

create extension if not exists "pgcrypto";

-- 1) الملف الشخصي: صف واحد لكل حساب، مرتبط بـauth.users.
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default 'المتعلم',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2) التقدم: حالة الدرس الواحد.
create table if not exists public.progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  day_number int not null check (day_number between 1 and 400),
  lesson_id text not null,
  mastery numeric(5, 4) not null default 0 check (mastery >= 0 and mastery <= 1),
  best_score numeric(5, 4) not null default 0 check (best_score >= 0 and best_score <= 1),
  attempts_count int not null default 0 check (attempts_count >= 0),
  minutes_spent int not null default 0 check (minutes_spent >= 0),
  updated_at timestamptz not null default now(),
  unique (user_id, lesson_id)
);

create index if not exists progress_user_idx on public.progress (user_id, updated_at desc);

-- 3) سجلات المزامنة: نسخة الخادم من صفوف التطبيق (progress, leitner, placement, settings).
--    المعرّف كيجي من العميل، والتزامن كيعاود يرسل نفس السجل بلا ما يتكرر.
create table if not exists public.sync_records (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null,
  entity_type text not null check (entity_type in ('progress', 'leitner', 'placement', 'settings')),
  payload jsonb not null default '{}'::jsonb,
  version int not null default 1 check (version > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create index if not exists sync_records_user_idx on public.sync_records (user_id, updated_at desc);

-- 4) RLS: كل مستخدم غير صفوفو.
alter table public.profiles enable row level security;
alter table public.progress enable row level security;
alter table public.sync_records enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles
  for select using (auth.uid() = id);

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own on public.profiles
  for insert with check (auth.uid() = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists progress_select_own on public.progress;
create policy progress_select_own on public.progress
  for select using (auth.uid() = user_id);

drop policy if exists progress_insert_own on public.progress;
create policy progress_insert_own on public.progress
  for insert with check (auth.uid() = user_id);

drop policy if exists progress_update_own on public.progress;
create policy progress_update_own on public.progress
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists progress_delete_own on public.progress;
create policy progress_delete_own on public.progress
  for delete using (auth.uid() = user_id);

drop policy if exists sync_records_select_own on public.sync_records;
create policy sync_records_select_own on public.sync_records
  for select using (auth.uid() = user_id);

drop policy if exists sync_records_insert_own on public.sync_records;
create policy sync_records_insert_own on public.sync_records
  for insert with check (auth.uid() = user_id);

drop policy if exists sync_records_update_own on public.sync_records;
create policy sync_records_update_own on public.sync_records
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists sync_records_delete_own on public.sync_records;
create policy sync_records_delete_own on public.sync_records
  for delete using (auth.uid() = user_id);

-- 5) صف الملف الشخصي كيتصاوب بوحدو ملي كيتسجل حساب جديد.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), 'المتعلم')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 6) تحديث updated_at تلقائياً.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_touch_updated_at on public.profiles;
create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function public.touch_updated_at();

drop trigger if exists progress_touch_updated_at on public.progress;
create trigger progress_touch_updated_at
  before update on public.progress
  for each row execute function public.touch_updated_at();

drop trigger if exists sync_records_touch_updated_at on public.sync_records;
create trigger sync_records_touch_updated_at
  before update on public.sync_records
  for each row execute function public.touch_updated_at();

-- 7) الصلاحيات: RLS وحدها ما كافيةش — خاص الجداول تكون ممنوحة للدور الصحيح.
--    anon (بلا تسجيل دخول) ما كيوصلش للبيانات نهائياً.
--    authenticated (المستخدم المسجل) كيوصل، وRLS كتحدد صفوفو.
grant usage on schema public to anon, authenticated;
revoke all on public.profiles, public.progress, public.sync_records from anon;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.progress to authenticated;
grant select, insert, update, delete on public.sync_records to authenticated;
