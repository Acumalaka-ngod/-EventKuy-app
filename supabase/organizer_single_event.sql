-- ============================================================
-- EventKuy - Batas satu event per organizer
-- Jalankan di Supabase Dashboard -> SQL Editor, setelah
-- `organizer_reporting.sql` (migrasi terakhir).
-- Aman dijalankan berulang (idempotent).
-- ============================================================
--
-- Isi:
--   1. Unique partial index `events_one_per_organizer_idx`: mencegah dua
--      INSERT bersamaan lolos dari pengecekan trigger.
--   2. Grant DELETE pada public.events untuk `authenticated`: izin dibatasi
--      RLS `events_delete_organizer` (hanya pemilik) dan trigger
--      `events_prevent_delete_with_tickets` (event bertiket tetap ditolak).
--   3. Update `guard_event_write`: menolak INSERT event baru bila organizer
--      sudah memiliki event.
--
-- Rollback:
--   drop index if exists public.events_one_per_organizer_idx;
--   revoke delete on table public.events from authenticated;
--   -- lalu jalankan ulang bagian guard_event_write dari security_hardening.sql

-- 1. Satu organizer = satu event. Event dengan organizer_id NULL (demo/seed)
--    tidak dibatasi. Index dibuat setelah data live dipastikan bersih.
create unique index if not exists events_one_per_organizer_idx
  on public.events (organizer_id)
  where organizer_id is not null;

-- 2. Izin hapus event milik sendiri. Kepemilikan tetap dijaga RLS
--    `events_delete_organizer`; event yang sudah memiliki tiket tetap
--    diblokir trigger `events_prevent_delete_with_tickets`.
revoke delete on table public.events from anon;
grant delete on table public.events to authenticated;

-- 3. Guard tulis event: salinan security_hardening.sql + cek batas INSERT.
create or replace function public.guard_event_write()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_sold integer := 0;
begin
  -- Operasi sistem (mis. delete_account) boleh melewati guard.
  if current_setting('eventkuy.system_write', true) = 'on' then
    return new;
  end if;

  if auth.uid() is not null and not public.is_admin() then
    if tg_op = 'INSERT' then
      if new.organizer_id is distinct from auth.uid() then
        raise exception 'organizer_id event harus sama dengan akun yang login.';
      end if;
      if new.organizer_profile_id is not null and not exists (
        select 1 from public.organizers
        where id = new.organizer_profile_id
          and owner_id = auth.uid()
      ) then
        raise exception 'Profil organizer tidak valid untuk akun ini.';
      end if;
      if exists (
        select 1 from public.events
        where organizer_id = new.organizer_id
      ) then
        raise exception 'Setiap organizer hanya dapat memiliki satu event. Ubah atau hapus event yang sudah ada.';
      end if;
    else
      if new.id is distinct from old.id
         or new.organizer_id is distinct from old.organizer_id
         or new.organizer_profile_id is distinct from old.organizer_profile_id
         or new.rating is distinct from old.rating
         or new.rating_count is distinct from old.rating_count
         or new.created_at is distinct from old.created_at then
        raise exception 'Kolom identitas, organizer, dan rating hanya dapat diubah admin.';
      end if;
    end if;
  end if;

  if tg_op = 'UPDATE' then
    select count(*) into v_sold
    from public.tickets
    where event_id = old.id and status in ('paid', 'checked_in');

    if new.price is distinct from old.price and v_sold > 0 then
      raise exception 'Harga tidak dapat diubah setelah ada tiket terjual.';
    end if;

    if new.quota > 0 and new.quota < v_sold then
      raise exception 'Kuota tidak boleh kurang dari % tiket yang sudah terjual.', v_sold;
    end if;
  end if;

  return new;
end;
$$;

revoke all on function public.guard_event_write() from public;
drop trigger if exists events_guard_write on public.events;
create trigger events_guard_write
  before insert or update on public.events
  for each row execute function public.guard_event_write();

-- Verifikasi read-only setelah migrasi:
-- select indexname from pg_indexes
--  where schemaname = 'public' and indexname = 'events_one_per_organizer_idx';
-- select has_table_privilege('authenticated', 'public.events', 'DELETE'); -- harus true
