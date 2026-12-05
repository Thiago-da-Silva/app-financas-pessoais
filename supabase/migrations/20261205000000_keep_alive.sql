-- =====================================================================
-- Keep-alive: evita que o projeto gratuito seja pausado por inatividade.
-- O workflow do GitHub chama keep_alive() duas vezes por dia; a função
-- grava numa tabela de controle (atividade real no banco).
-- A tabela não guarda nenhum dado de usuário e não é acessível pela API.
-- Pode ser executado mais de uma vez.
-- =====================================================================

create table if not exists public.heartbeat (
  id smallint primary key default 1 check (id = 1),
  last_ping timestamptz not null default now(),
  pings bigint not null default 0
);
alter table public.heartbeat enable row level security; -- sem políticas: ninguém lê/escreve pela API
insert into public.heartbeat (id) values (1) on conflict (id) do nothing;

create or replace function public.keep_alive()
returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  ts timestamptz;
begin
  update public.heartbeat set last_ping = now(), pings = pings + 1 where id = 1
  returning last_ping into ts;
  return ts;
end;
$$;

revoke execute on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon, authenticated;
