create extension if not exists pgcrypto with schema extensions;
create extension if not exists btree_gist with schema extensions;

create table public.arenas (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 2 and 100),
  accepts_outside_hours boolean not null,
  timezone text not null default 'America/Sao_Paulo',
  created_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  arena_id uuid not null references public.arenas(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.courts (
  id uuid primary key default gen_random_uuid(),
  arena_id uuid not null references public.arenas(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 60),
  hourly_rate numeric(10,2) not null default 0 check (hourly_rate >= 0),
  created_at timestamptz not null default now(),
  unique (arena_id, name),
  unique (arena_id, id)
);

create table public.operating_hours (
  id uuid primary key default gen_random_uuid(),
  arena_id uuid not null references public.arenas(id) on delete cascade,
  weekday smallint not null check (weekday between 0 and 6), -- Monday=0, Sunday=6
  is_open boolean not null,
  opens_at time,
  closes_at time,
  unique (arena_id, weekday),
  check (
    (is_open and opens_at is not null and closes_at is not null and opens_at < closes_at)
    or (not is_open and opens_at is null and closes_at is null)
  )
);

create or replace function public.enforce_max_three_courts()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.arena_id::text, 0));
  if (select count(*) from public.courts where arena_id = new.arena_id) >= 3 then
    raise exception using errcode = 'P0001', message = 'Cada arena pode cadastrar no máximo três quadras.';
  end if;
  return new;
end;
$$;

create trigger courts_limit_three
  before insert on public.courts
  for each row execute procedure public.enforce_max_three_courts();

create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  arena_id uuid not null references public.arenas(id) on delete cascade,
  court_id uuid not null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  customer_name text not null check (length(trim(customer_name)) between 1 and 120),
  customer_phone text not null check (length(trim(customer_phone)) between 7 and 30),
  status text not null default 'confirmed' check (status in ('confirmed', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (arena_id, court_id) references public.courts(arena_id, id) on delete cascade,
  check (ends_at > starts_at),
  exclude using gist (court_id with =, tstzrange(starts_at, ends_at, '[)') with &&)
    where (status = 'confirmed')
);

create index reservations_arena_start_idx on public.reservations(arena_id, starts_at);

create or replace function public.create_arena_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  new_arena_id uuid;
  arena_name text;
begin
  arena_name := nullif(trim(new.raw_user_meta_data ->> 'arena_name'), '');
  if arena_name is null then
    arena_name := 'Minha arena';
  end if;

  insert into public.arenas(name, accepts_outside_hours)
  values (
    arena_name,
    coalesce((new.raw_user_meta_data ->> 'accepts_outside_hours')::boolean, false)
  )
  returning id into new_arena_id;

  insert into public.profiles(id, arena_id) values (new.id, new_arena_id);
  return new;
end;
$$;

create trigger on_auth_user_created_create_arena
  after insert on auth.users
  for each row execute procedure public.create_arena_for_new_user();

create or replace function public.current_user_has_arena(target_arena uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.arena_id = target_arena
  );
$$;

create or replace function public.validate_reservation_hours()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  arena_record public.arenas%rowtype;
  local_start timestamp;
  local_end timestamp;
  weekday_index smallint;
  schedule public.operating_hours%rowtype;
begin
  if new.status = 'cancelled' then
    new.updated_at := now();
    return new;
  end if;

  select * into arena_record from public.arenas where id = new.arena_id;
  if not found then
    raise exception using errcode = '23503', message = 'Arena não encontrada.';
  end if;

  if not arena_record.accepts_outside_hours then
    local_start := new.starts_at at time zone arena_record.timezone;
    local_end := new.ends_at at time zone arena_record.timezone;
    if local_start::date <> local_end::date then
      raise exception using errcode = 'P0001', message = 'A reserva deve terminar no mesmo dia.';
    end if;
    weekday_index := (extract(isodow from local_start)::smallint - 1);
    select * into schedule from public.operating_hours
      where arena_id = new.arena_id and weekday = weekday_index;
    if not found or not schedule.is_open
      or local_start::time < schedule.opens_at
      or local_end::time > schedule.closes_at then
      raise exception using errcode = 'P0001', message = 'Esse horário fica fora do funcionamento regular da arena.';
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

create trigger reservations_validate_hours
  before insert or update of arena_id, court_id, starts_at, ends_at, status
  on public.reservations
  for each row execute procedure public.validate_reservation_hours();

alter table public.arenas enable row level security;
alter table public.profiles enable row level security;
alter table public.courts enable row level security;
alter table public.operating_hours enable row level security;
alter table public.reservations enable row level security;

create policy "members can read their arena"
  on public.arenas for select to authenticated
  using (public.current_user_has_arena(id));
create policy "members can update their arena"
  on public.arenas for update to authenticated
  using (public.current_user_has_arena(id))
  with check (public.current_user_has_arena(id));

create policy "users can read their profile"
  on public.profiles for select to authenticated using (id = (select auth.uid()));

create policy "members manage their courts"
  on public.courts for all to authenticated
  using (public.current_user_has_arena(arena_id))
  with check (public.current_user_has_arena(arena_id));

create policy "members manage their hours"
  on public.operating_hours for all to authenticated
  using (public.current_user_has_arena(arena_id))
  with check (public.current_user_has_arena(arena_id));

create policy "members manage their reservations"
  on public.reservations for all to authenticated
  using (public.current_user_has_arena(arena_id))
  with check (public.current_user_has_arena(arena_id));

grant usage on schema public to authenticated;
grant select, update on public.arenas to authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.courts, public.operating_hours to authenticated;
grant select, insert, update on public.reservations to authenticated;
grant execute on function public.current_user_has_arena(uuid) to authenticated;
