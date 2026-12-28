-- ============================================================
-- EventKuy - Proteksi password organizer/admin
-- Jalankan di Supabase Dashboard -> SQL Editor setelah
-- organizer_single_event.sql. File ini idempotent.
--
-- Aturan bisnis: akun dengan role organizer/admin tidak boleh
-- mengganti atau mereset password-nya sendiri lewat aplikasi.
-- Aplikasi memblokir di UI/provider, dan trigger ini menjadi
-- penjaga terakhir di database (termasuk bila client memanggil
-- endpoint Auth Supabase secara langsung).
-- ============================================================

create or replace function public.guard_organizer_password_change()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_role text;
begin
  -- Hanya bereaksi saat hash password benar-benar berubah.
  if new.encrypted_password is not distinct from old.encrypted_password then
    return new;
  end if;

  -- Jalur provisioning admin (SQL Editor):
  --   set local eventkuy.allow_organizer_password_change = 'on';
  if coalesce(
    current_setting('eventkuy.allow_organizer_password_change', true),
    ''
  ) = 'on' then
    return new;
  end if;

  select p.role
    into v_role
  from public.profiles p
  where p.id = new.id;

  if v_role in ('organizer', 'admin') then
    raise exception using
      errcode = 'P0001',
      message = 'ORGANIZER_PASSWORD_LOCKED: Password akun organizer/admin tidak dapat diubah dari aplikasi.';
  end if;

  return new;
end;
$$;

revoke all on function public.guard_organizer_password_change()
  from public, anon, authenticated;

drop trigger if exists guard_organizer_password_change on auth.users;
create trigger guard_organizer_password_change
  before update of encrypted_password on auth.users
  for each row execute function public.guard_organizer_password_change();
