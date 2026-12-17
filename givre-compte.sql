-- Givre : récupération de compte (pseudo + mot de passe) et sauvegarde en ligne des données.
-- À lancer une seule fois dans Supabase (projet cnoaizuvnfaavjgnxubi) > SQL Editor > New query > Run.

create table if not exists public.givre_state(
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.givre_state enable row level security;
drop policy if exists givre_state_select on public.givre_state;
drop policy if exists givre_state_insert on public.givre_state;
drop policy if exists givre_state_update on public.givre_state;
create policy givre_state_select on public.givre_state for select to authenticated using (auth.uid() = user_id);
create policy givre_state_insert on public.givre_state for insert to authenticated with check (auth.uid() = user_id);
create policy givre_state_update on public.givre_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select, insert, update on public.givre_state to authenticated;

-- Identifiant de connexion d'un pseudo (l'adresse est fabriquée à partir de l'id, elle ne change pas si on renomme le pseudo).
create or replace function public.givre_login_email(p_pseudo text)
returns text language sql security definer set search_path = public as $$
  select 'givre-' || id::text || '@clercmilo1-commits.github.io'
  from profiles where lower(pseudo) = lower(trim(p_pseudo)) limit 1;
$$;
grant execute on function public.givre_login_email(text) to anon, authenticated;

notify pgrst, 'reload schema';
