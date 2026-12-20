-- 0003_challenge_rpc.sql
-- تحدي مع صاحب: الانضمام بكود كيدوز عبر دوال security definer.
--
-- علاش: سياسة القراءة فـchallenges كتسمح غير للمنشئ والأعضاء، فصاحبك ما يقدرش
-- يلقى التحدي بالكود قبل ما يولي عضو (RLS كتحجب الصف). وحتى الإدخال المباشر
-- فـchallenge_members كيطيح (403) حيت upsert كيحتاج UPDATE ما ممنوحش.
-- الحل: دوال صغيرة security definer كتتحقق من auth.uid() وكتصاوب/كتلحق/كتكتب
-- الدقائق، والقراءة كتبقى عبر RLS العادية.

create or replace function public.create_challenge(p_code text, p_display_name text)
returns table (id uuid, code text, created_by uuid)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_id uuid;
  v_code text := upper(trim(coalesce(p_code, '')));
begin
  if v_uid is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if v_code !~ '^[A-Z0-9]{6}$' then
    raise exception 'code must be 6 letters or digits' using errcode = '22023';
  end if;

  insert into public.challenges (code, created_by)
  values (v_code, v_uid)
  returning challenges.id into v_id;

  insert into public.challenge_members (challenge_id, user_id, display_name)
  values (v_id, v_uid, left(coalesce(nullif(trim(p_display_name), ''), 'متعلم'), 24))
  on conflict (challenge_id, user_id) do nothing;

  return query select c.id, c.code, c.created_by from public.challenges c where c.id = v_id;
end;
$$;

create or replace function public.join_challenge(p_code text, p_display_name text)
returns table (id uuid, code text, created_by uuid)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_id uuid;
  v_code text := upper(trim(coalesce(p_code, '')));
begin
  if v_uid is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if v_code = '' then
    raise exception 'code is required' using errcode = '22023';
  end if;

  select c.id into v_id from public.challenges c where c.code = v_code;
  if v_id is null then
    -- بلا نتيجة: العميل كيفهمها «ما لقيناش تحدي بهاد الكود».
    return;
  end if;

  insert into public.challenge_members (challenge_id, user_id, display_name)
  values (v_id, v_uid, left(coalesce(nullif(trim(p_display_name), ''), 'متعلم'), 24))
  on conflict (challenge_id, user_id)
  do update set display_name = excluded.display_name;

  return query select c.id, c.code, c.created_by from public.challenges c where c.id = v_id;
end;
$$;

create or replace function public.set_challenge_minutes(p_challenge_id uuid, p_week_start date, p_minutes integer)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if not public.is_challenge_member(p_challenge_id, v_uid) then
    raise exception 'not a member' using errcode = '42501';
  end if;

  insert into public.challenge_minutes (challenge_id, user_id, week_start, minutes, updated_at)
  values (p_challenge_id, v_uid, p_week_start, greatest(coalesce(p_minutes, 0), 0), now())
  on conflict (challenge_id, user_id, week_start)
  do update set
    minutes = greatest(public.challenge_minutes.minutes, excluded.minutes),
    updated_at = now();
end;
$$;

revoke all on function public.create_challenge(text, text) from public;
revoke all on function public.join_challenge(text, text) from public;
revoke all on function public.set_challenge_minutes(uuid, date, integer) from public;
grant execute on function public.create_challenge(text, text) to authenticated;
grant execute on function public.join_challenge(text, text) to authenticated;
grant execute on function public.set_challenge_minutes(uuid, date, integer) to authenticated;
