# Növbəm

Salon, bərbər və klinikalar üçün onlayn növbə sistemi.

**Texnologiyalar:** HTML, CSS, JavaScript, Supabase (PostgreSQL)

## İmkanlar
- İstifadəçi qeydiyyatı və giriş
- Onlayn növbə (bir saata bir yazılış, ən çox 2 aktiv növbə)
- Biznes qeydiyyatı müraciəti
- Row Level Security və verilənlər bazası məhdudiyyətləri

## Quraşdırma
1. Supabase-də layihə yaradın.
2. SQL Editor-də `schema.sql` faylını işə salın.
3. `index.html` faylında `SUPABASE_URL` və `SUPABASE_KEY` (yalnız publishable açar) dəyərlərini yazın.
4. GitHub-da Settings → Pages bölməsindən saytı yayımlayın.

> `sb_secret_` açarını, `service_role` açarını və database parolunu repoya əlavə etməyin.
