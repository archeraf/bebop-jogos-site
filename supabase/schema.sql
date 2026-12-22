-- Bebop Jogos: rode no Supabase em SQL Editor > New query > cole tudo > Run

-- Quem pode editar o site (e-mails das contas Google/e-mail autorizadas)
create table if not exists public.admins (email text primary key);
alter table public.admins enable row level security;
create or replace function public.is_admin() returns boolean
  language sql stable security definer set search_path = public as
  $$ select exists (select 1 from public.admins where lower(email) = lower(auth.jwt()->>'email')) $$;
create policy "admin ve admins" on public.admins for select to authenticated using (public.is_admin());

create table if not exists public.config (chave text primary key, valor text);
create table if not exists public.carrossel (
  id uuid primary key default gen_random_uuid(), imagem_url text not null,
  legenda text, descricao text, ordem int not null default 0);
create table if not exists public.agenda (
  id uuid primary key default gen_random_uuid(),
  dia text not null check (dia in ('SEG','TER','QUA','QUI','SEX','SAB','DOM')),
  jogos text[] not null default '{}', horario text, ordem int not null default 0);
create table if not exists public.acervo (
  id uuid primary key default gen_random_uuid(), nome text not null,
  min int not null default 1, max int not null default 4, tempo int,
  categoria text, imagem_url text, ordem int not null default 0);
create table if not exists public.horarios (
  id uuid primary key default gen_random_uuid(), dias text not null, horas text not null,
  ordem int not null default 0);

-- Regras: todo mundo lê, só admin edita
do $$ declare t text; begin
  foreach t in array array['config','carrossel','agenda','acervo','horarios'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "publico le" on public.%I for select using (true)', t);
    execute format('create policy "admin edita" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t);
  end loop; end $$;

-- Permissões (projetos novos do Supabase não liberam as tabelas sozinhos)
grant select on public.config, public.carrossel, public.agenda, public.acervo, public.horarios to anon, authenticated;
grant insert, update, delete on public.config, public.carrossel, public.agenda, public.acervo, public.horarios to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

-- Imagens
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
  values ('imagens','imagens', true, 5242880, array['image/jpeg','image/png','image/webp'])
  on conflict (id) do update set file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
create policy "publico ve imagens" on storage.objects for select using (bucket_id = 'imagens');
create policy "admin envia imagens" on storage.objects for insert to authenticated with check (bucket_id = 'imagens' and public.is_admin());
create policy "admin remove imagens" on storage.objects for delete to authenticated using (bucket_id = 'imagens' and public.is_admin());

-- Conteúdo inicial (o mesmo que está no site hoje)
insert into public.config values ('aviso_topo','Torneios toda semana') on conflict do nothing;
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/madrugadao.jpg','Promoção','Último Madrugadão, 19 de dezembro, das 22h às 5h',0);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/agenda.jpg','Agenda de torneios','Agenda semanal de torneios',1);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/loja.jpg','A loja','Interior da loja',2);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/torneio.jpg','Torneios','Jogadores em volta de uma mesa',3);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/vencedores.jpg','Vencedores','Vencedores com seus prêmios',4);
insert into public.agenda (dia,jogos,ordem) values ('SEG',array['Pokémon']::text[],0);
insert into public.agenda (dia,jogos,ordem) values ('TER',array['Flesh and Blood']::text[],1);
insert into public.agenda (dia,jogos,ordem) values ('QUA',array['Dragon Ball','Lorcana','Yu-Gi-Oh!','Riftbound']::text[],2);
insert into public.agenda (dia,jogos,ordem) values ('QUI',array['Pauper']::text[],3);
insert into public.agenda (dia,jogos,ordem) values ('SEX',array['Commander 500','Boardgames']::text[],4);
insert into public.agenda (dia,jogos,ordem) values ('SAB',array['One Piece']::text[],5);

-- TROQUE pelo seu e-mail e o do dono da loja:
insert into public.admins values ('SEU_EMAIL@gmail.com') on conflict do nothing;
