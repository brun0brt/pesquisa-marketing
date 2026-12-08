-- Rode uma vez no Supabase: SQL Editor > New query > cole tudo > Run.
-- Antes, troque SEU_EMAIL_AQUI pelo e-mail que você vai usar para entrar no painel.

create table if not exists public.surveys (
  id text primary key,
  config jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.responses (
  id uuid primary key default gen_random_uuid(),
  survey_id text not null references public.surveys(id) on delete cascade,
  created_at timestamptz not null default now(),
  answers jsonb not null,
  constraint answers_is_object check (jsonb_typeof(answers) = 'object'),
  constraint answers_size check (pg_column_size(answers) < 20000)
);
create index if not exists responses_survey_created on public.responses (survey_id, created_at);

create table if not exists public.admins (
  email text primary key
);

alter table public.surveys   enable row level security;
alter table public.responses enable row level security;
alter table public.admins    enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where lower(email) = lower(auth.jwt() ->> 'email'));
$$;

-- Administradores: cada um só vê a própria linha (usado pelo painel para checar acesso).
drop policy if exists "admin ve a si mesmo" on public.admins;
create policy "admin ve a si mesmo" on public.admins for select to authenticated
  using (lower(email) = lower(auth.jwt() ->> 'email'));

-- Pesquisa: qualquer pessoa lê; só administradores criam ou alteram.
drop policy if exists "todos leem pesquisa" on public.surveys;
create policy "todos leem pesquisa" on public.surveys for select to anon, authenticated using (true);
drop policy if exists "admin grava pesquisa" on public.surveys;
create policy "admin grava pesquisa" on public.surveys for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Respostas: qualquer pessoa envia; só administradores leem e apagam.
drop policy if exists "todos enviam resposta" on public.responses;
create policy "todos enviam resposta" on public.responses for insert to anon, authenticated
  with check (true);
drop policy if exists "admin le respostas" on public.responses;
create policy "admin le respostas" on public.responses for select to authenticated using (public.is_admin());
drop policy if exists "admin apaga respostas" on public.responses;
create policy "admin apaga respostas" on public.responses for delete to authenticated using (public.is_admin());

-- Pesquisa inicial vazia (o painel preenche ao salvar) e seu acesso de administrador.
insert into public.surveys (id, config) values ('principal', '{}'::jsonb) on conflict (id) do nothing;
insert into public.admins (email) values ('SEU_EMAIL_AQUI') on conflict do nothing;

-- Central de marketing (Início, Projetos, Calendário, Conteúdo, Ideias, Métricas, Marca).
-- Uma tabela só; cada linha é um item (kind: project, task, post, idea, event, mdef, mval, brand).
create table if not exists public.items (
  id uuid primary key,
  kind text not null,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint items_size check (pg_column_size(data) < 3000000)
);
create index if not exists items_kind on public.items (kind);
alter table public.items enable row level security;
drop policy if exists "admin usa itens" on public.items;
create policy "admin usa itens" on public.items for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
