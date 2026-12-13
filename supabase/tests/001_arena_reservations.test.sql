begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at)
values (
  'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
  'owner-a@example.test', crypt('password', gen_salt('bf')), now(),
  '{"arena_name":"Arena Teste","accepts_outside_hours":false}', now(), now()
) on conflict (id) do nothing;
insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at)
values (
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
  'owner-b@example.test', crypt('password', gen_salt('bf')), now(),
  '{"arena_name":"Arena Externa","accepts_outside_hours":true}', now(), now()
) on conflict (id) do nothing;
insert into public.courts (arena_id, name, hourly_rate)
select arena_id, 'Quadra 1', 80 from public.profiles where id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
on conflict (arena_id, name) do nothing;
insert into public.operating_hours (arena_id, weekday, is_open, opens_at, closes_at)
select arena_id, 0, true, '08:00', '22:00' from public.profiles where id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
on conflict (arena_id, weekday) do nothing;
insert into public.courts (arena_id, name, hourly_rate)
select arena_id, 'Quadra B', 95 from public.profiles where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
on conflict (arena_id, name) do nothing;
insert into public.operating_hours (arena_id, weekday, is_open, opens_at, closes_at)
select arena_id, 0, true, '08:00', '22:00' from public.profiles where id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
on conflict (arena_id, weekday) do nothing;

set local role authenticated;
select set_config('request.jwt.claim.sub', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', true);
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa","role":"authenticated"}', true);

select is((select count(*)::int from public.arenas), 1, 'a pessoa autenticada vê somente sua arena');
select is((select name from public.arenas limit 1), 'Arena Teste', 'a inscrição cria a arena com os dados informados');
select is((select accepts_outside_hours from public.arenas limit 1), false, 'a inscrição salva a escolha sobre horário excepcional');
select is((select count(*)::int from public.courts), 1, 'a pessoa autenticada vê sua quadra');

insert into public.reservations (arena_id, court_id, starts_at, ends_at, customer_name, customer_phone)
select p.arena_id, c.id, '2026-12-14 10:00:00-03', '2026-12-14 11:30:00-03', 'Cliente A', '11999990000'
from public.profiles p join public.courts c on c.arena_id = p.arena_id
where p.id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
select is((select count(*)::int from public.reservations), 1, 'a equipe cria reserva dentro do horário regular');

select throws_ok(
  $$insert into public.reservations (arena_id, court_id, starts_at, ends_at, customer_name, customer_phone)
    select p.arena_id, c.id, '2026-12-14 07:00:00-03', '2026-12-14 08:00:00-03', 'Cliente B', '11999990001'
    from public.profiles p join public.courts c on c.arena_id = p.arena_id
    where p.id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'$$,
  'P0001', 'Esse horário fica fora do funcionamento regular da arena.',
  'recusa reserva fora do horário se a arena não permitir exceções'
);
select throws_ok(
  $$insert into public.reservations (arena_id, court_id, starts_at, ends_at, customer_name, customer_phone)
    select p.arena_id, c.id, '2026-12-14 11:00:00-03', '2026-12-14 12:00:00-03', 'Cliente C', '11999990002'
    from public.profiles p join public.courts c on c.arena_id = p.arena_id
    where p.id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'$$,
  '23P01', null, 'recusa sobreposição de horário na mesma quadra'
);

select lives_ok(
  $$update public.reservations set ends_at = '2026-12-14 11:45:00-03' where customer_name = 'Cliente A'$$,
  'a equipe pode editar uma reserva'
);
select lives_ok(
  $$update public.reservations set status = 'cancelled' where customer_name = 'Cliente A'$$,
  'a equipe pode cancelar uma reserva'
);
select is((select count(*)::int from public.reservations where status = 'cancelled'), 1, 'a reserva cancelada permanece no histórico');

insert into public.reservations (arena_id, court_id, starts_at, ends_at, customer_name, customer_phone)
select p.arena_id, c.id, '2026-12-14 10:30:00-03', '2026-12-14 11:00:00-03', 'Cliente D', '11999990003'
from public.profiles p join public.courts c on c.arena_id = p.arena_id
where p.id = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
select is((select count(*)::int from public.reservations where status = 'confirmed'), 1, 'o horário liberado pode receber nova reserva');

select set_config('request.jwt.claim.sub', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', true);
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb","role":"authenticated"}', true);
insert into public.reservations (arena_id, court_id, starts_at, ends_at, customer_name, customer_phone)
select p.arena_id, c.id, '2026-12-14 23:00:00-03', '2026-12-15 00:00:00-03', 'Cliente Externo', '11999990004'
from public.profiles p join public.courts c on c.arena_id = p.arena_id
where p.id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
select is((select count(*)::int from public.reservations where customer_name = 'Cliente Externo'), 1, 'a arena que aceita exceções pode reservar fora do horário regular');

select * from finish();
rollback;
