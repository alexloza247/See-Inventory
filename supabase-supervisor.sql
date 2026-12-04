-- Separar gerentes, colaboradores y supervisores
alter table public.profiles add column if not exists role text not null default 'gerente';
-- roles permitidos: gerente, colaborador, supervisor
-- Actualizar existentes a gerente por defecto (ya están así)
update public.profiles set role='gerente' where role is null or role='';

-- Función para saber si el usuario actual es supervisor
create or replace function public.is_supervisor() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.profiles where id=auth.uid() and role='supervisor');
$$;

-- Tabla de sucursales asignadas al supervisor
create table if not exists public.supervisor_sucursales (
  supervisor_id uuid not null references auth.users(id) on delete cascade,
  branch text not null,
  created_at timestamptz default now(),
  primary key (supervisor_id, branch)
);
grant select, insert, update, delete on public.supervisor_sucursales to authenticated;
grant select, insert, update, delete on public.supervisor_sucursales to service_role;
alter table public.supervisor_sucursales enable row level security;
drop policy if exists "supervisor_sucursales_select_own" on public.supervisor_sucursales;
create policy "supervisor_sucursales_select_own" on public.supervisor_sucursales
  for select using (supervisor_id = auth.uid());

create or replace function public.my_supervisor_branches() returns setof text
language sql stable security definer set search_path = public as $$
  select branch from public.supervisor_sucursales where supervisor_id = auth.uid();
$$;

-- Inventarios: supervisor ve solo sus sucursales asignadas
drop policy if exists "inventories_select_supervisor" on public.inventories;
create policy "inventories_select_supervisor" on public.inventories
  for select using (public.is_supervisor() and branch in (select branch from public.my_supervisor_branches()));
