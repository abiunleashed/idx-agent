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
