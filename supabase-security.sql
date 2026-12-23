-- LXPHERE Cloud private Storage access rules
-- Review this file before running it in Supabase SQL Editor.
-- These rules support object paths beginning with the authenticated user's UUID:
--   <auth.uid()>/<filename>
--   <auth.uid()>/workspace/<filename>

update storage.buckets
set public = false
where id = 'lxphere-user-files';

drop policy if exists "LXPHERE users read own files" on storage.objects;
create policy "LXPHERE users read own files"
on storage.objects for select
to authenticated
using (
  bucket_id = 'lxphere-user-files'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "LXPHERE users upload own files" on storage.objects;
create policy "LXPHERE users upload own files"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'lxphere-user-files'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "LXPHERE users update own files" on storage.objects;
create policy "LXPHERE users update own files"
on storage.objects for update
to authenticated
using (
  bucket_id = 'lxphere-user-files'
  and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
  bucket_id = 'lxphere-user-files'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "LXPHERE users delete own files" on storage.objects;
create policy "LXPHERE users delete own files"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'lxphere-user-files'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Important:
-- Do not add anonymous/public policies to this bucket.
-- Test with two separate authenticated accounts before storing real customer data.
