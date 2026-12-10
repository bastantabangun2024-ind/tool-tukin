-- 0009_penyimpanan.sql — statistik pemakaian penyimpanan database
--
-- Supabase Free memberi kuota database 500 MB. Panel admin menampilkan berapa
-- persen kuota itu terpakai lewat endpoint /api/admin/penyimpanan, yang
-- memanggil fungsi di bawah ini dengan service role (hanya baca ukuran).
--
-- Aman dijalankan ulang.

begin;

create or replace function public.penyimpanan_database()
returns jsonb
language sql
security definer
set search_path = public, pg_catalog
as $$
  select jsonb_build_object(
    'total_bytes', pg_database_size(current_database()),
    'diambil_pada', now(),
    'tabel', coalesce((
      select jsonb_agg(
               jsonb_build_object('nama', c.relname, 'bytes', pg_total_relation_size(c.oid))
               order by pg_total_relation_size(c.oid) desc
             )
        from pg_class c
        join pg_namespace n on n.oid = c.relnamespace
       where n.nspname = 'public'
         and c.relkind = 'r'
    ), '[]'::jsonb)
  );
$$;

comment on function public.penyimpanan_database() is
  'Ukuran database dan tiap tabel public, untuk kartu penyimpanan di dasbor admin';

-- Hanya server (service_role) yang boleh membaca; pengguna biasa tidak.
revoke all on function public.penyimpanan_database() from public, anon, authenticated;
grant execute on function public.penyimpanan_database() to service_role;

commit;
