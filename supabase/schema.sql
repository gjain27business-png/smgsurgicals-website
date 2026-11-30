-- SMG Surgicals website database
-- Paste this whole file into Supabase → SQL Editor → New query → Run.
-- Safe to run again: it only creates what is missing.

-- ---------- Admins (who may open the dashboard) ----------
create table if not exists public.admins (
  email text primary key
);
-- Add your login email (the one you create under Authentication → Users):
insert into public.admins (email) values ('smgsurgicals@gmail.com') on conflict do nothing;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where email = (auth.jwt() ->> 'email'));
$$;

-- ---------- B2B leads ----------
create table if not exists public.leads (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 120),
  company text check (char_length(company) <= 160),
  email text check (char_length(email) <= 160),
  phone text check (char_length(phone) <= 40),
  partnership text check (char_length(partnership) <= 60),
  product text check (char_length(product) <= 160),
  volume text check (char_length(volume) <= 120),
  location text check (char_length(location) <= 120),
  message text check (char_length(message) <= 3000),
  source text check (char_length(source) <= 60),
  status text not null default 'New',
  notes text,
  follow_up date
);

-- ---------- Job applications ----------
create table if not exists public.applications (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 120),
  email text check (char_length(email) <= 160),
  phone text check (char_length(phone) <= 40),
  city text check (char_length(city) <= 120),
  role text check (char_length(role) <= 120),
  qualification text check (char_length(qualification) <= 160),
  experience text check (char_length(experience) <= 60),
  current_job text check (char_length(current_job) <= 200),
  notice text check (char_length(notice) <= 60),
  why text check (char_length(why) <= 3000),
  resume_link text check (char_length(resume_link) <= 500),
  status text not null default 'New',
  notes text
);

-- ---------- Chatbot questions ----------
create table if not exists public.chat_logs (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  question text not null check (char_length(question) between 1 and 500),
  matched text check (char_length(matched) <= 60),
  answered boolean not null default true,
  session text check (char_length(session) <= 40)
);

-- ---------- Visitor events (no cookies, no personal data) ----------
create table if not exists public.page_events (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  event text not null check (char_length(event) <= 40),      -- 'view', 'section', 'click'
  label text check (char_length(label) <= 80),               -- section id or button name
  source text check (char_length(source) <= 60),             -- 'card', 'google', 'whatsapp', 'direct'...
  device text check (char_length(device) <= 20),             -- 'phone', 'tablet', 'desktop'
  region text check (char_length(region) <= 60),             -- browser time zone, e.g. Asia/Kolkata
  lang text check (char_length(lang) <= 20),
  session text check (char_length(session) <= 40)
);

-- ---------- Editable website content ----------
create table if not exists public.site_content (
  key text primary key,          -- 'products_range', 'faq', 'badges'
  value jsonb not null,
  updated_at timestamptz not null default now()
);

-- ---------- Row level security ----------
alter table public.admins       enable row level security;
alter table public.leads        enable row level security;
alter table public.applications enable row level security;
alter table public.chat_logs    enable row level security;
alter table public.page_events  enable row level security;
alter table public.site_content enable row level security;

-- Public website may only ADD rows (never read, change or delete)
drop policy if exists "public insert leads" on public.leads;
create policy "public insert leads" on public.leads for insert to anon, authenticated
  with check (status = 'New' and notes is null and follow_up is null);
drop policy if exists "public insert applications" on public.applications;
create policy "public insert applications" on public.applications for insert to anon, authenticated
  with check (status = 'New' and notes is null);
drop policy if exists "public insert chat" on public.chat_logs;
create policy "public insert chat" on public.chat_logs for insert to anon, authenticated with check (true);
drop policy if exists "public insert events" on public.page_events;
create policy "public insert events" on public.page_events for insert to anon, authenticated with check (true);

-- Public website may READ the editable content
drop policy if exists "public read content" on public.site_content;
create policy "public read content" on public.site_content for select to anon, authenticated using (true);

-- Admins: full access
drop policy if exists "admin leads" on public.leads;
create policy "admin leads" on public.leads for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin applications" on public.applications;
create policy "admin applications" on public.applications for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin chat" on public.chat_logs;
create policy "admin chat" on public.chat_logs for select to authenticated using (public.is_admin());
drop policy if exists "admin events" on public.page_events;
create policy "admin events" on public.page_events for select to authenticated using (public.is_admin());
drop policy if exists "admin content" on public.site_content;
create policy "admin content" on public.site_content for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin self" on public.admins;
create policy "admin self" on public.admins for select to authenticated using (email = (auth.jwt() ->> 'email'));

create index if not exists leads_created_idx on public.leads (created_at desc);
create index if not exists apps_created_idx on public.applications (created_at desc);
create index if not exists events_created_idx on public.page_events (created_at desc);
create index if not exists chat_created_idx on public.chat_logs (created_at desc);

-- ---------- API access (needed when "Grant API access to new tables" is off) ----------
grant usage on schema public to anon, authenticated;
grant insert on public.leads, public.applications, public.chat_logs, public.page_events to anon, authenticated;
grant select on public.site_content to anon, authenticated;
grant select, update, delete on public.leads, public.applications to authenticated;
grant select on public.chat_logs, public.page_events, public.admins to authenticated;
grant insert, update, delete on public.site_content to authenticated;
grant execute on function public.is_admin() to anon, authenticated;
