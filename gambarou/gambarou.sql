-- Gambarou : une ligne de données par compte, visible seulement par son propriétaire.
create table if not exists public.gb_state(
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.gb_state enable row level security;
drop policy if exists gb_state_select on public.gb_state;
drop policy if exists gb_state_insert on public.gb_state;
drop policy if exists gb_state_update on public.gb_state;
create policy gb_state_select on public.gb_state for select to authenticated using (auth.uid() = user_id);
create policy gb_state_insert on public.gb_state for insert to authenticated with check (auth.uid() = user_id);
create policy gb_state_update on public.gb_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select, insert, update on public.gb_state to authenticated;
