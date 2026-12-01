-- Növbəm: Supabase > SQL Editor-də bir dəfə işə salın.
create table public.businesses (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  business_name text not null check (char_length(trim(business_name)) between 2 and 80),
  category text not null check (category in ('salon','berber','klinika')),
  owner_name text not null check (char_length(trim(owner_name)) between 2 and 60),
  phone text not null check (phone ~ '^\+?[0-9 ()-]{7,20}$'),
  email text not null check (char_length(email) <= 120 and email ~ '^[^@ ]+@[^@ ]+\.[^@ ]+$'),
  city text not null check (char_length(trim(city)) between 2 and 40)
);

create table public.bookings (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('salon','berber','klinika')),
  service text not null check (char_length(service) between 2 and 80),
  day date not null,
  slot text not null check (slot in ('10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00')),
  customer_name text not null check (char_length(trim(customer_name)) between 2 and 30),
  phone text not null check (phone ~ '^\+?[0-9 ()-]{7,20}$'),
  email text not null,
  unique (category, day, slot)   -- eyni saata iki nəfər yazıla bilməz
);

-- İstifadəçi məlumatını hesabdan götürür və limiti yoxlayır.
create function public.prepare_booking() returns trigger
language plpgsql security definer set search_path = '' as $$
declare u record;
declare local_now timestamp := now() at time zone 'Asia/Baku';
begin
  select email, email_confirmed_at, raw_user_meta_data as meta into u
    from auth.users where id = auth.uid();
  if u.email_confirmed_at is null then
    raise exception 'e-pocht tesdiqlenmeyib';
  end if;
  new.user_id := auth.uid();
  new.email := u.email;
  new.customer_name := u.meta->>'name';
  new.phone := u.meta->>'phone';
  if new.day + new.slot::time <= local_now or new.day > local_now::date + 30 then
    raise exception 'tarix uygun deyil';
  end if;
  perform pg_advisory_xact_lock(hashtext(new.user_id::text));
  if (select count(*) from public.bookings b
      where b.user_id = new.user_id and b.day + b.slot::time > local_now) >= 2 then
    raise exception 'limit: 2 aktiv novbe' using errcode = 'P0010';
  end if;
  return new;
end $$;
create trigger prepare_booking before insert on public.bookings
  for each row execute function public.prepare_booking();

alter table public.businesses enable row level security;
alter table public.bookings enable row level security;

-- Saytdan yalnız ƏLAVƏ etmək olar. Oxumaq, dəyişmək və silmək olmaz.
revoke all on public.businesses, public.bookings from anon, authenticated;
grant insert (business_name, category, owner_name, phone, email, city) on public.businesses to anon;
grant insert (category, service, day, slot) on public.bookings to authenticated;

create policy "sayt biznes qeydiyyati elave edir" on public.businesses
  for insert to anon with check (true);
create policy "istifadeci oz novbesini elave edir" on public.bookings
  for insert to authenticated with check (user_id = auth.uid());

-- Sayt yalnız dolu saatları görür, ad və telefonları yox.
create function public.taken_slots(p_category text, p_day date)
returns setof text language sql security definer set search_path = '' stable
as $$ select slot from public.bookings where category = p_category and day = p_day $$;
revoke all on function public.taken_slots(text, date) from public;
grant execute on function public.taken_slots(text, date) to anon, authenticated;
