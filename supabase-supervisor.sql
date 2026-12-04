-- See Inventory: supervisores y sus sucursales
-- Pegar en el SQL Editor del proyecto KeepInventory y ejecutar (idempotente).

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

-- Función: sucursales del supervisor actual
create or replace function public.my_supervisor_branches() returns setof text
language sql stable security definer set search_path = public as $$
  select branch from public.supervisor_sucursales where supervisor_id = auth.uid();
$$;

-- Inventarios: el supervisor puede ver los de sus sucursales asignadas
drop policy if exists "inventories_select_supervisor" on public.inventories;
create policy "inventories_select_supervisor" on public.inventories
  for select using (branch in (select branch from public.my_supervisor_branches()));

-- Ejemplo: asignar sucursales a un supervisor (cambiar el UUID y las sucursales)
-- insert into public.supervisor_sucursales (supervisor_id, branch) values
--   ('UUID-DEL-SUPERVISOR','FILADELFIA'),
--   ('UUID-DEL-SUPERVISOR','SAN ANTONIO')
-- on conflict do nothing;
