-- PDF en Storage para See Inventory
-- 1. Columna pdf_url en inventories
alter table public.inventories add column if not exists pdf_url text;

-- 2. Bucket público para PDFs
insert into storage.buckets (id, name, public) values ('inventory-pdfs', 'inventory-pdfs', true)
on conflict (id) do nothing;

-- 3. Políticas de Storage: lectura pública, escritura para usuarios autenticados
create policy "PDFs públicos lectura" on storage.objects for select using (bucket_id = 'inventory-pdfs');
create policy "Usuarios autenticados pueden subir PDFs" on storage.objects for insert with check (bucket_id = 'inventory-pdfs' and auth.role() = 'authenticated');
create policy "Usuarios autenticados pueden actualizar PDFs" on storage.objects for update using (bucket_id = 'inventory-pdfs' and auth.role() = 'authenticated');
