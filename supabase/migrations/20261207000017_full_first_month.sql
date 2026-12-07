-- Egasining qarori (2026-12-07): birinchi oy ham to'liq olinadi.
-- O'quvchi (yoki guruh) oy o'rtasida boshlansa ham oylik summa to'liq hisoblanadi; faqat oy o'rtasida
-- ketganda (o'quvchi yoki guruh tugagan sana) oxirgi dars kunigacha proporsional qoladi.
-- Oyda o'quvchining birorta darsi bo'lmasa — hisob yaratilmaydi (avvalgidek).
-- (src/lib/finance.ts: chargeForMonth bilan bir xil). Mavjud hisoblarga tegilmaydi.

create or replace function public.generate_monthly_charges(p_month text default to_char(now() at time zone 'Asia/Tashkent', 'YYYY-MM'))
returns int language plpgsql security definer set search_path = public as $$
declare
  n int;
  due int := coalesce((select (value->>'payment_due_day')::int from settings where key = 'center'), 10);
begin
  if auth.uid() is not null and not public.has_role('owner', 'admin', 'manager', 'accountant') then
    raise exception 'forbidden';
  end if;
  with calc as (
    select e.student_id, e.group_id, e.start_date,
      coalesce(e.payment_day, g.payment_day, due) as pay_day,
      coalesce(e.monthly_price, nullif(g.monthly_price, 0), c.monthly_price) as price,
      public.lesson_days(g.days, p_month, null, null) as total,
      public.lesson_days(g.days, p_month, greatest(g.start_date, e.start_date), least(g.end_date, e.end_date)) as mine,
      public.lesson_days(g.days, p_month, null, least(g.end_date, e.end_date)) as billed,
      coalesce(e.discount_percent, 0) as dp, coalesce(e.discount_amount, 0) as da
    from enrollments e
    join groups g on g.id = e.group_id and g.status = 'active'
    join courses c on c.id = g.course_id
    where e.status in ('active', 'left', 'finished')
  ), amounts as (
    select student_id, group_id, start_date, pay_day, round(price * billed / nullif(total, 0)) as base, dp, da
    from calc where mine > 0 and total > 0
  )
  insert into charges (student_id, group_id, month, amount, discount, due_date)
  select student_id, group_id, p_month,
    round(greatest(0, base * (1 - dp / 100) - da) / 1000) * 1000,
    base - greatest(0, base * (1 - dp / 100) - da),
    public.due_date_for(p_month, pay_day, start_date)
  from amounts
  where greatest(0, base * (1 - dp / 100) - da) > 0
  on conflict (student_id, group_id, month) do nothing;
  get diagnostics n = row_count;
  return n;
end $$;
