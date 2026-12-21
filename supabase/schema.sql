-- Bebop Jogos: rode no Supabase em SQL Editor > New query > cole tudo > Run

-- Quem pode editar o site (e-mails das contas Google/e-mail autorizadas)
create table if not exists public.admins (email text primary key);
alter table public.admins enable row level security;
create or replace function public.is_admin() returns boolean
  language sql stable security definer set search_path = public as
  $$ select exists (select 1 from public.admins where email = auth.jwt()->>'email') $$;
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

-- Imagens
insert into storage.buckets (id, name, public) values ('imagens','imagens', true) on conflict (id) do nothing;
create policy "publico ve imagens" on storage.objects for select using (bucket_id = 'imagens');
create policy "admin envia imagens" on storage.objects for insert to authenticated with check (bucket_id = 'imagens' and public.is_admin());
create policy "admin remove imagens" on storage.objects for delete to authenticated using (bucket_id = 'imagens' and public.is_admin());

-- Conteúdo inicial (o mesmo que está no site hoje)
insert into public.config values ('aviso_topo','Aberto hoje') on conflict do nothing;
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/madrugadao.jpg','Promoção','Último Madrugadão, 19 de dezembro, das 22h às 5h',0);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/agenda.png','Agenda de torneios','Agenda semanal de torneios',1);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/loja.jpg','A loja','Interior da loja',2);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/torneio.jpg','Torneios','Jogadores em volta de uma mesa',3);
insert into public.carrossel (imagem_url,legenda,descricao,ordem) values ('https://archeraf.github.io/bebop-jogos-site/images/vencedores.jpg','Vencedores','Vencedores com seus prêmios',4);
insert into public.agenda (dia,jogos,ordem) values ('SEG',array['Pokémon']::text[],0);
insert into public.agenda (dia,jogos,ordem) values ('TER',array['Flesh and Blood']::text[],1);
insert into public.agenda (dia,jogos,ordem) values ('QUA',array['Dragon Ball','Lorcana','Yu-Gi-Oh!','Riftbound']::text[],2);
insert into public.agenda (dia,jogos,ordem) values ('QUI',array['Pauper']::text[],3);
insert into public.agenda (dia,jogos,ordem) values ('SEX',array['Commander 500','Boardgames']::text[],4);
insert into public.agenda (dia,jogos,ordem) values ('SAB',array['One Piece']::text[],5);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Catan',3,4,90,'Estratégia',0);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Ticket to Ride',2,5,60,'Família',1);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Dixit',3,6,30,'Festa',2);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Azul',2,4,40,'Família',3);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Codenames',4,8,20,'Festa',4);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Terraforming Mars',1,5,120,'Estratégia',5);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Patchwork',2,2,30,'Dupla',6);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Wingspan',1,5,70,'Estratégia',7);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('7 Wonders Duel',2,2,30,'Dupla',8);
insert into public.acervo (nome,min,max,tempo,categoria,ordem) values ('Exploding Kittens',2,5,15,'Festa',9);
insert into public.horarios (dias,horas,ordem) values ('Segunda a sexta','14h às 22h',0);
insert into public.horarios (dias,horas,ordem) values ('Sábado','10h às 23h',1);
insert into public.horarios (dias,horas,ordem) values ('Domingo','14h às 20h',2);

-- TROQUE pelo seu e-mail e o do dono da loja:
insert into public.admins values ('SEU_EMAIL@gmail.com') on conflict do nothing;
