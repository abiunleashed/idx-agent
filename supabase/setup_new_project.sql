-- Sepadan: full database setup for a NEW, empty Supabase project.
-- Generated from supabase/migrations/0001-0003 + supabase/seed.sql. Run once in the SQL Editor.
-- (Existing projects: run only the migrations they have not had yet.)

-- ===================== supabase/migrations/0001_init.sql =====================
-- Sepadan: initial database schema (Supabase / Postgres)
--
-- Rules enforced here, not just in the app:
--   * one review per user per car            (unique constraint)
--   * one like/dislike per user per car      (primary key)
--   * users can only write/edit their own rows (row level security)
--   * hidden (moderated) reviews are not publicly readable

-- ---------------------------------------------------------------------------
-- Profiles (one per signed-in user)
-- ---------------------------------------------------------------------------
create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 40),
  city         text,
  is_moderator boolean not null default false,
  created_at   timestamptz not null default now()
);

-- Create a profile automatically when someone signs up.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'name', 'Pengguna'));
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create function public.is_moderator() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select is_moderator from public.profiles where id = auth.uid()), false);
$$;

-- ---------------------------------------------------------------------------
-- Catalog
-- ---------------------------------------------------------------------------
create table public.cars (
  id            text primary key,              -- e.g. 'toyota-innova-zenix'
  brand         text not null,
  model         text not null,
  body_type     text not null check (body_type in ('mpv','suv','lcgc','hatchback','sedan','ev')),
  generation    text not null,
  price_min_idr bigint not null check (price_min_idr > 0),
  price_max_idr bigint not null check (price_max_idr >= price_min_idr),
  price_source  text,                          -- where/when the new-car price came from
  tint          text not null default '#56606E',
  created_at    timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Owner reviews
-- ---------------------------------------------------------------------------
create table public.reviews (
  id                uuid primary key default gen_random_uuid(),
  car_id            text not null references public.cars (id),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  model_year        int  not null check (model_year between 1980 and 2100),
  variant           text,
  price_paid_idr    bigint not null check (price_paid_idr between 10000000 and 50000000000),
  condition         text not null check (condition in ('new','used')),
  city              text,
  months_owned      int  not null default 0 check (months_owned between 0 and 600),
  overall           int  not null check (overall between 1 and 5),
  build_quality     int  not null check (build_quality between 1 and 5),
  comfort           int  not null check (comfort between 1 and 5),
  fuel              int  not null check (fuel between 1 and 5),
  after_sales       int  not null check (after_sales between 1 and 5),
  worth_it          text not null check (worth_it in ('yes','unsure','no')),
  would_buy_again   boolean not null,
  pros              text[] not null default '{}',
  cons              text[] not null default '{}',
  body              text not null check (char_length(body) between 30 and 5000),
  status            text not null default 'published' check (status in ('published','hidden')),
  verified_purchase boolean not null default false,   -- set only by moderators
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (user_id, car_id)
);

create index reviews_car_idx on public.reviews (car_id) where status = 'published';

create table public.review_photos (
  id           uuid primary key default gen_random_uuid(),
  review_id    uuid not null references public.reviews (id) on delete cascade,
  storage_path text not null,                 -- path inside the 'review-photos' bucket
  caption      text check (char_length(caption) <= 200),
  sentiment    text not null check (sentiment in ('positive','negative')),
  position     int  not null default 0,
  created_at   timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Quick like / dislike (anyone signed in, separate from owner scores)
-- ---------------------------------------------------------------------------
create table public.car_votes (
  user_id    uuid not null references public.profiles (id) on delete cascade,
  car_id     text not null references public.cars (id),
  vote       text not null check (vote in ('up','down')),
  created_at timestamptz not null default now(),
  primary key (user_id, car_id)
);

-- ---------------------------------------------------------------------------
-- Reports ("this review is fake / abusive")
-- ---------------------------------------------------------------------------
create table public.review_reports (
  id          uuid primary key default gen_random_uuid(),
  review_id   uuid not null references public.reviews (id) on delete cascade,
  reporter_id uuid not null references public.profiles (id) on delete cascade,
  reason      text not null check (reason in ('fake','abusive','personal_data','spam','other')),
  note        text,
  resolved    boolean not null default false,
  created_at  timestamptz not null default now(),
  unique (review_id, reporter_id)
);

-- ---------------------------------------------------------------------------
-- Per-car summary used by the feed and the car page
-- ---------------------------------------------------------------------------
create view public.car_stats with (security_invoker = true) as
select
  c.id as car_id,
  count(r.id)                                              as review_count,
  avg(r.overall)                                           as avg_overall,
  avg((r.worth_it = 'yes')::int)                           as worth_yes,
  avg(r.would_buy_again::int)                              as buy_again,
  avg(r.price_paid_idr)                                    as avg_paid_idr,
  min(r.price_paid_idr)                                    as min_paid_idr,
  max(r.price_paid_idr)                                    as max_paid_idr,
  avg(r.build_quality) as avg_build_quality,
  avg(r.comfort)       as avg_comfort,
  avg(r.fuel)          as avg_fuel,
  avg(r.after_sales)   as avg_after_sales,
  (select count(*) from public.car_votes v where v.car_id = c.id and v.vote = 'up')   as likes,
  (select count(*) from public.car_votes v where v.car_id = c.id and v.vote = 'down') as dislikes
from public.cars c
left join public.reviews r on r.car_id = c.id and r.status = 'published'
group by c.id;

-- ---------------------------------------------------------------------------
-- Fields only moderators may change. Without this, an owner could un-hide a
-- moderated review (or mark it verified) simply by editing it.
-- ---------------------------------------------------------------------------
create function public.protect_review_fields() returns trigger
language plpgsql set search_path = public as $$
begin
  -- auth.uid() is null for admin/server connections (SQL editor, service role): allow those.
  if auth.uid() is not null and not public.is_moderator() then
    new.status            := old.status;
    new.verified_purchase := old.verified_purchase;
    new.user_id           := old.user_id;
    new.car_id            := old.car_id;
  end if;
  new.updated_at := now();
  return new;
end $$;

create trigger reviews_protect_fields before update on public.reviews
  for each row execute function public.protect_review_fields();

create function public.protect_profile_fields() returns trigger
language plpgsql set search_path = public as $$
begin
  -- auth.uid() is null for admin/server connections (SQL editor, service role): allow those.
  if auth.uid() is not null and not public.is_moderator() then
    new.is_moderator := old.is_moderator;
  end if;
  return new;
end $$;

create trigger profiles_protect_fields before update on public.profiles
  for each row execute function public.protect_profile_fields();

-- ---------------------------------------------------------------------------
-- Row level security
-- ---------------------------------------------------------------------------
alter table public.profiles       enable row level security;
alter table public.cars           enable row level security;
alter table public.reviews        enable row level security;
alter table public.review_photos  enable row level security;
alter table public.car_votes      enable row level security;
alter table public.review_reports enable row level security;

create policy "profiles readable by all"  on public.profiles for select using (true);
create policy "update own profile"        on public.profiles for update using (auth.uid() = id)
  with check (auth.uid() = id);

create policy "cars readable by all"      on public.cars for select using (true);

create policy "published reviews readable" on public.reviews for select
  using (status = 'published' or user_id = auth.uid() or public.is_moderator());
create policy "insert own review" on public.reviews for insert
  with check (user_id = auth.uid() and status = 'published' and verified_purchase = false);
create policy "update own review" on public.reviews for update
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "delete own review" on public.reviews for delete using (user_id = auth.uid());
create policy "moderators manage reviews" on public.reviews for update
  using (public.is_moderator()) with check (public.is_moderator());

create policy "photos readable with review" on public.review_photos for select
  using (exists (select 1 from public.reviews r where r.id = review_id
                 and (r.status = 'published' or r.user_id = auth.uid() or public.is_moderator())));
create policy "manage photos of own review" on public.review_photos for all
  using (exists (select 1 from public.reviews r where r.id = review_id and r.user_id = auth.uid()))
  with check (exists (select 1 from public.reviews r where r.id = review_id and r.user_id = auth.uid()));

create policy "votes readable by all" on public.car_votes for select using (true);
create policy "manage own vote"       on public.car_votes for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "file a report"           on public.review_reports for insert with check (reporter_id = auth.uid());
create policy "moderators read reports" on public.review_reports for select using (public.is_moderator());
create policy "moderators resolve"      on public.review_reports for update using (public.is_moderator());

-- ---------------------------------------------------------------------------
-- Photo storage: users upload into a folder named after their user id
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public) values ('review-photos', 'review-photos', true)
on conflict (id) do nothing;

create policy "upload own photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'review-photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "delete own photos" on storage.objects for delete to authenticated
  using (bucket_id = 'review-photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- ===================== supabase/migrations/0002_storage_select_own.sql =====================
-- Fix: users could not delete their own review photos.
--
-- Supabase Storage only deletes files the caller is allowed to SELECT. 0001 gave
-- insert and delete rights but no select right, so remove() silently did nothing
-- and replaced/deleted photos stayed in the bucket.
--
-- Public viewing is unaffected: the bucket is public, so photos are served by URL
-- without this policy. This only lets a user see (and therefore delete) files in
-- their own folder.

create policy "read own photos" on storage.objects for select to authenticated
  using (bucket_id = 'review-photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- ===================== supabase/migrations/0003_motorcycles_only.sql =====================
-- Sepadan is now a motorcycles-only app.
--
-- Renames the car tables/columns to motorcycle ones, replaces the categories,
-- lowers the minimum price (a used motorbike can cost a few million rupiah)
-- and removes the old car catalog. Run seed.sql afterwards to load motorcycles.
--
-- Only test data existed when this was written, so existing reviews/votes are cleared.

begin;

delete from public.car_votes;
delete from public.reviews;          -- photos and reports go with them (on delete cascade)
delete from public.cars;

drop view public.car_stats;

-- Catalog -------------------------------------------------------------------
alter table public.cars rename to motorcycles;
alter table public.motorcycles rename constraint cars_pkey to motorcycles_pkey;
alter table public.motorcycles rename column body_type to category;
alter table public.motorcycles rename constraint cars_price_min_idr_check to motorcycles_price_min_idr_check;
alter table public.motorcycles rename constraint cars_check to motorcycles_price_range_check;
alter table public.motorcycles drop constraint cars_body_type_check;
alter table public.motorcycles add constraint motorcycles_category_check
  check (category in ('matic','bebek','sport','naked','trail','klasik','listrik'));

-- Reviews -------------------------------------------------------------------
alter table public.reviews rename column car_id to motorcycle_id;
alter table public.reviews rename constraint reviews_car_id_fkey to reviews_motorcycle_id_fkey;
alter table public.reviews rename constraint reviews_user_id_car_id_key to reviews_user_id_motorcycle_id_key;
alter index public.reviews_car_idx rename to reviews_motorcycle_idx;
alter table public.reviews drop constraint reviews_price_paid_idr_check;
alter table public.reviews add constraint reviews_price_paid_idr_check
  check (price_paid_idr between 1000000 and 5000000000);

-- Votes ---------------------------------------------------------------------
alter table public.car_votes rename to motorcycle_votes;
alter table public.motorcycle_votes rename column car_id to motorcycle_id;
alter table public.motorcycle_votes rename constraint car_votes_pkey to motorcycle_votes_pkey;
alter table public.motorcycle_votes rename constraint car_votes_car_id_fkey to motorcycle_votes_motorcycle_id_fkey;
alter table public.motorcycle_votes rename constraint car_votes_user_id_fkey to motorcycle_votes_user_id_fkey;
alter table public.motorcycle_votes rename constraint car_votes_vote_check to motorcycle_votes_vote_check;

-- The moderation trigger referred to the old column name.
create or replace function public.protect_review_fields() returns trigger
language plpgsql set search_path = public as $$
begin
  -- auth.uid() is null for admin/server connections (SQL editor, service role): allow those.
  if auth.uid() is not null and not public.is_moderator() then
    new.status            := old.status;
    new.verified_purchase := old.verified_purchase;
    new.user_id           := old.user_id;
    new.motorcycle_id     := old.motorcycle_id;
  end if;
  new.updated_at := now();
  return new;
end $$;

-- Per-model summary ---------------------------------------------------------
create view public.motorcycle_stats with (security_invoker = true) as
select
  m.id as motorcycle_id,
  count(r.id)                                              as review_count,
  avg(r.overall)                                           as avg_overall,
  avg((r.worth_it = 'yes')::int)                           as worth_yes,
  avg(r.would_buy_again::int)                              as buy_again,
  avg(r.price_paid_idr)                                    as avg_paid_idr,
  min(r.price_paid_idr)                                    as min_paid_idr,
  max(r.price_paid_idr)                                    as max_paid_idr,
  avg(r.build_quality) as avg_build_quality,
  avg(r.comfort)       as avg_comfort,
  avg(r.fuel)          as avg_fuel,
  avg(r.after_sales)   as avg_after_sales,
  (select count(*) from public.motorcycle_votes v where v.motorcycle_id = m.id and v.vote = 'up')   as likes,
  (select count(*) from public.motorcycle_votes v where v.motorcycle_id = m.id and v.vote = 'down') as dislikes
from public.motorcycles m
left join public.reviews r on r.motorcycle_id = m.id and r.status = 'published'
group by m.id;

commit;

-- ===================== supabase/seed.sql =====================
-- Starter motorcycle catalog (same as app/src/data/motorcycles.ts).
-- Prices are APPROXIMATE and must be replaced with a verified, dated source before launch.
insert into public.motorcycles (id, brand, model, category, generation, price_min_idr, price_max_idr, price_source, tint) values
  ('honda-beat', 'Honda', 'BeAT', 'matic', '2020–sekarang', 18500000, 19600000, 'approximate, unverified', '#B23A48'),
  ('honda-vario-125', 'Honda', 'Vario 125', 'matic', '2022–sekarang', 23000000, 24500000, 'approximate, unverified', '#3B4A6B'),
  ('honda-vario-160', 'Honda', 'Vario 160', 'matic', '2022–sekarang', 27000000, 30500000, 'approximate, unverified', '#2F3B52'),
  ('honda-scoopy', 'Honda', 'Scoopy', 'matic', '2020–sekarang', 22500000, 23500000, 'approximate, unverified', '#C27B5A'),
  ('honda-pcx-160', 'Honda', 'PCX 160', 'matic', '2021–sekarang', 33000000, 41000000, 'approximate, unverified', '#4A4E57'),
  ('honda-adv-160', 'Honda', 'ADV 160', 'matic', '2022–sekarang', 37000000, 40500000, 'approximate, unverified', '#56603F'),
  ('yamaha-nmax', 'Yamaha', 'NMAX', 'matic', '2020–sekarang', 31000000, 41000000, 'approximate, unverified', '#24425E'),
  ('yamaha-aerox', 'Yamaha', 'Aerox', 'matic', '2020–sekarang', 29000000, 36000000, 'approximate, unverified', '#1F5C73'),
  ('yamaha-fazzio', 'Yamaha', 'Fazzio Hybrid', 'matic', '2022–sekarang', 22000000, 23000000, 'approximate, unverified', '#6E8F87'),
  ('yamaha-mio-m3', 'Yamaha', 'Mio M3', 'matic', '2014–sekarang', 17000000, 18000000, 'approximate, unverified', '#7A5C8C'),
  ('yamaha-xmax', 'Yamaha', 'XMAX 250', 'matic', '2017–sekarang', 66000000, 70000000, 'approximate, unverified', '#2E3440'),
  ('honda-supra-x-125', 'Honda', 'Supra X 125', 'bebek', '2014–sekarang', 19500000, 20500000, 'approximate, unverified', '#7A4A3A'),
  ('honda-revo', 'Honda', 'Revo', 'bebek', '2014–sekarang', 16000000, 17500000, 'approximate, unverified', '#5E5A4B'),
  ('honda-cbr150r', 'Honda', 'CBR150R', 'sport', '2021–sekarang', 37000000, 41000000, 'approximate, unverified', '#A33333'),
  ('yamaha-r15', 'Yamaha', 'R15', 'sport', '2022–sekarang', 39000000, 50000000, 'approximate, unverified', '#1E3F8A'),
  ('suzuki-gsx-r150', 'Suzuki', 'GSX-R150', 'sport', '2017–sekarang', 33000000, 34000000, 'approximate, unverified', '#2B5C9A'),
  ('kawasaki-ninja-250', 'Kawasaki', 'Ninja 250', 'sport', '2018–sekarang', 70000000, 90000000, 'approximate, unverified', '#3E7A3A'),
  ('yamaha-vixion', 'Yamaha', 'Vixion', 'naked', '2017–sekarang', 30000000, 31000000, 'approximate, unverified', '#3A3F4A'),
  ('honda-cb150r', 'Honda', 'CB150R Streetfire', 'naked', '2021–sekarang', 31000000, 32000000, 'approximate, unverified', '#8C3B2E'),
  ('honda-crf150l', 'Honda', 'CRF150L', 'trail', '2017–sekarang', 36000000, 37000000, 'approximate, unverified', '#9E4A2A'),
  ('kawasaki-klx150', 'Kawasaki', 'KLX150', 'trail', '2018–sekarang', 32000000, 36000000, 'approximate, unverified', '#4E7A2E'),
  ('kawasaki-w175', 'Kawasaki', 'W175', 'klasik', '2017–sekarang', 33000000, 37000000, 'approximate, unverified', '#6B5A3E'),
  ('honda-em1', 'Honda', 'EM1 e:', 'listrik', '2023–sekarang', 40000000, 41000000, 'approximate, unverified', '#3E7A6A'),
  ('alva-one', 'Alva', 'One', 'listrik', '2022–sekarang', 37000000, 40000000, 'approximate, unverified', '#4A6E73')
on conflict (id) do nothing;

