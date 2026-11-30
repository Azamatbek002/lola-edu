-- Xavfsizlik (2026-11-30): ko'rinishlar (view) faqat o'qish uchun.
-- staff_directory — security definer view: u orqali kirgan har qanday foydalanuvchi profiles jadvaliga
-- RLS'ni chetlab yozishi mumkin edi (masalan, o'qituvchi o'z rolini o'zgartirishi). Ilova bu ko'rinishlarni
-- faqat o'qiydi, shuning uchun yozish huquqlari olib tashlanadi. Ma'lumot o'chirilmaydi.

revoke insert, update, delete, truncate, references, trigger on public.staff_directory from public, anon, authenticated;
revoke insert, update, delete, truncate, references, trigger on public.student_balances from public, anon, authenticated;
grant select on public.staff_directory to authenticated;
grant select on public.student_balances to authenticated;

-- Linter ogohlantirishi: funksiya search_path'i qat'iy belgilanadi (xatti-harakati o'zgarmaydi)
alter function public.can_edit_speaking() set search_path = public;
