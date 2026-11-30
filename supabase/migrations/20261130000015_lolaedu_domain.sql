-- Asosiy domen: https://lolaedu.uz (2026-11-30). Eski https://lola-edu.vercel.app ham ishlashda davom etadi.
-- Ma'lumot o'chirilmaydi: to'lov havolalari uchun sayt manzili faqat eski standart qiymat turgan bo'lsa almashtiriladi
-- (rahbar Sozlamalarda o'zi kiritgan boshqa manzilga tegilmaydi), funksiyadagi zaxira manzil yangilanadi.

update settings
set value = jsonb_set(value, '{site_url}', to_jsonb('https://lolaedu.uz'::text))
where key = 'online_pay'
  and coalesce(nullif(value->>'site_url', ''), 'https://lola-edu.vercel.app') = 'https://lola-edu.vercel.app';

/** O'quvchi uchun to'lov havolasi matni (onlayn to'lov ulanmagan bo'lsa — bo'sh) */
create or replace function public.pay_link_text(p_code text, p_amount numeric) returns text
language sql stable security definer set search_path = public as $$
  select case
    when coalesce(op.value->>'payme_merchant_id', '') = '' and coalesce(op.value->>'click_service_id', '') = '' then ''
    else chr(10) || 'Onlayn to''lash (Payme, Click): ' || rtrim(coalesce(nullif(op.value->>'site_url', ''), 'https://lolaedu.uz'), '/')
         || '/pay/' || p_code || case when p_amount > 0 then '?a=' || round(p_amount)::bigint else '' end
  end
  from settings op where op.key = 'online_pay'
$$;
revoke all on function public.pay_link_text(text, numeric) from public, anon, authenticated;
