-- Esquema vigente de Compra Clara. Refleja las migraciones aplicadas en Supabase.
create extension if not exists pgcrypto;

create table public.supermarkets (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 name text not null, sort_order integer not null default 0,
 is_active boolean not null default true, created_at timestamptz not null default now(),
 unique(owner_id,name), unique(id,owner_id)
);
create table public.categories (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 name text not null, parent_id uuid, sort_order integer not null default 0,
 created_at timestamptz not null default now(), unique(owner_id,name), unique(id,owner_id),
 constraint categories_parent_owner_fkey foreign key(parent_id,owner_id)
   references public.categories(id,owner_id) on delete set null(parent_id)
);
create table public.products (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 category_id uuid, name text not null, search_name text not null, notes text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 unique(id,owner_id),
 constraint products_category_owner_fkey foreign key(category_id,owner_id)
   references public.categories(id,owner_id) on delete set null(category_id)
);
create table public.store_products (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 product_id uuid not null, supermarket_id uuid not null,
 brand text, package_quantity numeric(12,3), package_unit text,
 units_per_pack numeric(12,3) not null default 1,
 standard_price numeric(10,2), previous_price numeric(10,2),
 promo_price numeric(10,2), promo_starts_at date, promo_ends_at date,
 promo_active boolean not null default false, price_updated_at timestamptz,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint store_products_product_owner_fkey foreign key(product_id,owner_id)
   references public.products(id,owner_id) on delete cascade,
 constraint store_products_supermarket_owner_fkey foreign key(supermarket_id,owner_id)
   references public.supermarkets(id,owner_id) on delete cascade
);

create index products_search_name_idx on public.products using gin(to_tsvector('simple',search_name));
create index products_owner_category_idx on public.products(owner_id,category_id);
create index categories_parent_owner_idx on public.categories(parent_id,owner_id);
create index products_category_owner_idx on public.products(category_id,owner_id);
create index store_products_product_idx on public.store_products(product_id);
create index store_products_supermarket_idx on public.store_products(supermarket_id);
create index store_products_owner_idx on public.store_products(owner_id);
create index store_products_product_owner_idx on public.store_products(product_id,owner_id);
create index store_products_supermarket_owner_idx on public.store_products(supermarket_id,owner_id);

create or replace function public.normalize_search_text(input_text text)
returns text language sql immutable set search_path=pg_catalog as $$
 select translate(lower(coalesce(input_text,'')),
 'áàäâãåéèëêíìïîóòöôõúùüûñç','aaaaaaeeeeiiiiooooouuuunc');
$$;
create or replace function public.keep_one_previous_price()
returns trigger language plpgsql set search_path=pg_catalog as $$
begin
 if old.standard_price is distinct from new.standard_price then
   new.previous_price:=old.standard_price; new.price_updated_at:=now();
 end if;
 new.updated_at:=now(); return new;
end; $$;
create trigger store_products_previous_price before update on public.store_products
for each row execute function public.keep_one_previous_price();

create or replace function public.set_product_search_name()
returns trigger language plpgsql set search_path=pg_catalog as $$
begin
 new.search_name:=public.normalize_search_text(new.name);
 new.updated_at:=now(); return new;
end; $$;
create trigger products_search_name before insert or update of name on public.products
for each row execute function public.set_product_search_name();

alter table public.supermarkets enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.store_products enable row level security;

create policy "Owners manage their supermarkets" on public.supermarkets
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "Owners manage their categories" on public.categories
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "Owners manage their products" on public.products
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "Owners manage their store products" on public.store_products
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);

grant select,insert,update,delete on public.supermarkets,public.categories,public.products,public.store_products to authenticated;
