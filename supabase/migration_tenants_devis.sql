-- WeFlow — DRAFT migration (not applied): multi-tenant companies + devis
-- Review on an isolated Sandbox before any production use. Does not touch existing data.
-- Assumption: existing WeFlow tables (clients/contracts/invoices/...) will gain company_id;
-- this file creates the tenant core and the devis detail tables to migrate towards.

create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  activity text,
  manager text,
  phone text,
  email text,
  wilaya text,
  commune text,
  address text,
  rc text,
  nif text,
  support_phone text,
  logo_data_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.devis (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  number text not null,
  client_name text not null,
  client_id uuid,
  date date not null default current_date,
  valid_until date,
  tva numeric(5,2) not null default 19,
  discount numeric(12,2) not null default 0,
  subtotal numeric(12,2) not null default 0,
  total numeric(12,2) not null default 0,
  status text not null default 'brouillon' check (status in ('brouillon','envoye','accepte','refuse','converti')),
  notes text,
  converted_invoice_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (company_id, number)
);

create table if not exists public.devis_items (
  id uuid primary key default gen_random_uuid(),
  devis_id uuid not null references public.devis(id) on delete cascade,
  position int not null default 1,
  description text not null,
  qty numeric(12,2) not null default 1,
  unit_price numeric(12,2) not null default 0,
  line_total numeric(12,2) generated always as (qty * unit_price) stored
);

create index if not exists devis_company_idx on public.devis(company_id);
create index if not exists devis_items_devis_idx on public.devis_items(devis_id);

alter table public.companies enable row level security;
alter table public.devis enable row level security;
alter table public.devis_items enable row level security;

-- TODO before enabling: define owner model (auth.users -> companies.owner_id)
-- and write policies: members of a company can CRUD only rows with their company_id.
-- Until then, keep policies restrictive (no public access) and test on Sandbox only.
create policy "no public access (draft)" on public.companies for all to authenticated using (false) with check (false);
create policy "no public access (draft)" on public.devis for all to authenticated using (false) with check (false);
create policy "no public access (draft)" on public.devis_items for all to authenticated using (false) with check (false);

comment on table public.companies is 'DRAFT tenant core for WeFlow — review on Sandbox before use';
comment on table public.devis is 'DRAFT devis (quotes) — review on Sandbox before use';
