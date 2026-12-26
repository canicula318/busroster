-- Keep-alive: ping() now records a heartbeat (a real write), so the twice-daily
-- GitHub Action counts as database activity. No family data is read or exposed.
create table if not exists private.heartbeat (
  id int primary key default 1 check (id = 1),
  last_ping timestamptz not null default now(),
  pings bigint not null default 0
);
insert into private.heartbeat (id) values (1) on conflict do nothing;

create or replace function public.ping() returns int
language sql volatile security definer set search_path = ''
as $$
  update private.heartbeat set last_ping = now(), pings = pings + 1 where id = 1;
  select 1;
$$;
revoke execute on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;
