-- Sistema de tickets Nanis Boutique · lista del equipo sincronizada con los usuarios de Supabase
-- Pegar completo en Supabase → SQL Editor → Run. Se puede correr más de una vez sin problema.
--
-- Qué arregla:
--  1. Un usuario nuevo (Authentication → Users → Add user) aparece enseguida como responsable.
--  2. Un usuario eliminado desaparece de la lista y ya no puede ver ni tocar tickets,
--     aunque tenga la página abierta.

-- 1. Tabla con el equipo: una fila por cada usuario de Supabase
create table if not exists public.equipo (
  id     uuid primary key references auth.users(id) on delete cascade,  -- al eliminar el usuario se borra solo
  email  text not null
);

-- Copiar los usuarios que ya existen
insert into public.equipo (id, email)
select id, lower(email) from auth.users where email is not null
on conflict (id) do update set email = excluded.email;

-- Borrar filas de usuarios que ya no existen (por si acaso)
delete from public.equipo e where not exists (select 1 from auth.users u where u.id = e.id);

-- 2. Mantenerla al día sola: al crear o cambiar el correo de un usuario
create or replace function public.sync_equipo() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email is not null then
    insert into public.equipo (id, email) values (new.id, lower(new.email))
    on conflict (id) do update set email = excluded.email;
  end if;
  return new;
end $$;

drop trigger if exists equipo_sync on auth.users;
create trigger equipo_sync after insert or update of email on auth.users
  for each row execute function public.sync_equipo();

-- 3. ¿Quien inició sesión sigue en el equipo?
create or replace function public.es_equipo() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.equipo where id = auth.uid());
$$;

-- 4. Seguridad: solo el equipo actual puede leer y escribir
alter table public.equipo enable row level security;
drop policy if exists "equipo_leer" on public.equipo;
create policy "equipo_leer" on public.equipo for select to authenticated using (public.es_equipo());

drop policy if exists "tickets_leer"   on public.tickets;
drop policy if exists "tickets_crear"  on public.tickets;
drop policy if exists "tickets_editar" on public.tickets;
drop policy if exists "notas_leer"     on public.notes;
drop policy if exists "notas_agregar"  on public.notes;

create policy "tickets_leer"   on public.tickets for select to authenticated using (public.es_equipo());
create policy "tickets_crear"  on public.tickets for insert to authenticated
  with check (public.es_equipo() and status <> 'Solucionado');
create policy "tickets_editar" on public.tickets for update to authenticated
  using (public.es_equipo() and status <> 'Solucionado') with check (public.es_equipo());

create policy "notas_leer"     on public.notes for select to authenticated using (public.es_equipo());
create policy "notas_agregar"  on public.notes for insert to authenticated
  with check (public.es_equipo() and exists (select 1 from public.tickets t where t.id = ticket_id and t.status <> 'Solucionado'));

-- 5. Cambios en vivo de la lista del equipo
do $$ begin
  alter publication supabase_realtime add table public.equipo;
exception when duplicate_object then null; end $$;

-- Revisión: debe mostrar a cada persona del equipo actual
select email from public.equipo order by email;
