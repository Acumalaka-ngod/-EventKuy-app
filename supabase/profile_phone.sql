-- ============================================================
-- EventKuy - Nomor telepon pada profil pengguna
-- Jalankan di Supabase Dashboard -> SQL Editor, setelah
-- organizer_password_guard.sql (atau security_hardening.sql).
-- Aman dijalankan berulang (idempotent).
--
-- Nomor ini dipakai aplikasi untuk mengisi otomatis form checkout.
-- ============================================================

alter table public.profiles
  add column if not exists phone text not null default '';

-- Hanya pemilik baris (RLS profiles_update_own) yang boleh mengubah,
-- dan hanya kolom nama/avatar/nomor HP — role tetap terkunci.
revoke insert, delete, update on table public.profiles
  from anon, authenticated;
grant update (name, avatar_url, phone) on table public.profiles to authenticated;
