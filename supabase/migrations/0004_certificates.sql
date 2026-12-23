-- شهادات الإتمام + التحقق العمومي بالكود.
--
-- القاعدة: أي حد عندو الكود يقدر يشوف غير: الاسم، تاريخ الإصدار، الدورة،
-- المستوى، والحالة. ما كاين حتى user_id ولا إيميل فالتقرير العمومي.
-- الشهادة كتتصدر من التطبيق (السيرفر ولا RPC)، والقراءة العمومية بالكود فقط.

create table if not exists public.certificates (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  serial text not null,
  user_id uuid null,
  learner_name text not null,
  course_title text not null default 'رحلة الإنجليزية 60 يوماً',
  days_completed int not null default 60,
  total_days int not null default 60,
  level text not null,
  words_mastered int not null default 0,
  status text not null default 'valid', -- valid | revoked
  issued_at timestamptz not null default now(),
  revoked_at timestamptz null,
  constraint certificates_code_format check (code ~ '^[A-Z0-9]{6,12}$'),
  constraint certificates_status_valid check (status in ('valid', 'revoked'))
);

create index if not exists certificates_code_idx on public.certificates (code);
create index if not exists certificates_user_idx on public.certificates (user_id);

alter table public.certificates enable row level security;

-- ما كاين حتى قراءة مباشرة من الجدول: التحقق كيدوز عبر الدالة تحت
-- (security definer) باش ما يتكشفش user_id ولا حتى سطر كامل.
revoke all on public.certificates from anon, authenticated;

-- دالة التحقق: كترجع غير الحقول العمومية للكود المعطى.
create or replace function public.verify_certificate(p_code text)
returns table (
  learner_name text,
  course_title text,
  days_completed int,
  total_days int,
  level text,
  words_mastered int,
  status text,
  issued_at timestamptz
)
language sql
security definer
set search_path = public
as $$
  select c.learner_name,
         c.course_title,
         c.days_completed,
         c.total_days,
         c.level,
         c.words_mastered,
         c.status,
         c.issued_at
  from public.certificates c
  where upper(c.code) = upper(trim(p_code))
  limit 1;
$$;

revoke all on function public.verify_certificate(text) from public;
grant execute on function public.verify_certificate(text) to anon, authenticated;
