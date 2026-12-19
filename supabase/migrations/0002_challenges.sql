-- تحدي مع صاحب: كود قصير (6 حروف)، أعضاء، ودقائق الأسبوع لكل عضو.
-- RLS: كل واحد كيشوف غير التحديات اللي هو فيها، وكيكتب غير صفوفو.

create table if not exists public.challenges (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  created_by uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.challenge_members (
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  display_name text not null default '',
  joined_at timestamptz not null default now(),
  primary key (challenge_id, user_id)
);

create table if not exists public.challenge_minutes (
  challenge_id uuid not null references public.challenges (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  week_start date not null,
  minutes integer not null default 0 check (minutes >= 0),
  updated_at timestamptz not null default now(),
  primary key (challenge_id, user_id, week_start)
);

-- دالة مساعدة (security definer) باش ما يوقعش recursion فـRLS.
create or replace function public.is_challenge_member(target_challenge uuid, target_user uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.challenge_members m
    where m.challenge_id = target_challenge and m.user_id = target_user
  );
$$;

alter table public.challenges enable row level security;
alter table public.challenge_members enable row level security;
alter table public.challenge_minutes enable row level security;

revoke all on public.challenges from anon;
revoke all on public.challenge_members from anon;
revoke all on public.challenge_minutes from anon;
grant select, insert on public.challenges to authenticated;
grant select, insert on public.challenge_members to authenticated;
grant select, insert, update on public.challenge_minutes to authenticated;

drop policy if exists challenges_select_member on public.challenges;
create policy challenges_select_member on public.challenges
  for select to authenticated
  using (created_by = auth.uid() or public.is_challenge_member(id, auth.uid()));

drop policy if exists challenges_insert_own on public.challenges;
create policy challenges_insert_own on public.challenges
  for insert to authenticated
  with check (created_by = auth.uid());

drop policy if exists challenge_members_select_member on public.challenge_members;
create policy challenge_members_select_member on public.challenge_members
  for select to authenticated
  using (user_id = auth.uid() or public.is_challenge_member(challenge_id, auth.uid()));

drop policy if exists challenge_members_insert_self on public.challenge_members;
create policy challenge_members_insert_self on public.challenge_members
  for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists challenge_minutes_select_member on public.challenge_minutes;
create policy challenge_minutes_select_member on public.challenge_minutes
  for select to authenticated
  using (public.is_challenge_member(challenge_id, auth.uid()));

drop policy if exists challenge_minutes_upsert_self on public.challenge_minutes;
create policy challenge_minutes_upsert_self on public.challenge_minutes
  for insert to authenticated
  with check (user_id = auth.uid() and public.is_challenge_member(challenge_id, auth.uid()));

drop policy if exists challenge_minutes_update_self on public.challenge_minutes;
create policy challenge_minutes_update_self on public.challenge_minutes
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
