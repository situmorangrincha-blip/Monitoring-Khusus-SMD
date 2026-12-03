-- Web Vini: jalankan SELURUH isi file ini di Supabase > SQL Editor > Run
create table if not exists stores (
  id text primary key, name text not null, visit_day text, seq int, class text, freq text default 'MINGGUAN');
create table if not exists skus (
  code text primary key, aliases text[] default '{}', name text, brand text, category text, principal text,
  team text, price_dus numeric, price_source text, pcs_per_dus numeric, pcs_per_pack numeric);
create table if not exists sellout (
  id bigint generated always as identity primary key,
  trx_date date not null, store_id text not null, sku_code text not null,
  unit text not null default 'DUS', qty numeric not null, qty_dus numeric not null,
  created_at timestamptz default now());
create index if not exists sellout_date_idx on sellout (trx_date);
create table if not exists targets_store (
  period text not null, store_id text not null, target numeric default 0, primary key (period, store_id));
create table if not exists targets_pk (
  period text not null, type text not null, name text not null, target numeric default 0, primary key (period, type, name));
create table if not exists itg (
  store_id text primary key, class text, target_2m numeric, target_nov numeric, target_des numeric,
  reward_2m numeric, reward_1m numeric, actual_nov numeric, actual_des numeric);
create table if not exists history (
  store_id text not null, sku_code text not null, qty_last_month numeric default 0, qty_l3m numeric default 0,
  primary key (store_id, sku_code));

-- Akses: web memakai anon key + PIN di aplikasi. Data internal, jangan bagikan link/key ke orang luar.
do $$ declare t text; begin
  foreach t in array array['stores','skus','sellout','targets_store','targets_pk','itg','history'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "anon_all" on %I', t);
    execute format('create policy "anon_all" on %I for all to anon, authenticated using (true) with check (true)', t);
  end loop; end $$;
