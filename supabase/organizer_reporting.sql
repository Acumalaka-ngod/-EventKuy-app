-- ============================================================
-- EventKuy - Data peserta dan laporan organizer
-- Jalankan di Supabase Dashboard -> SQL Editor, setelah
-- `security_hardening.sql` (versi final RPC checkout/check-in).
-- Aman dijalankan berulang (idempotent).
-- ============================================================
--
-- Kenapa memakai RPC, bukan policy SELECT biasa?
--   1. RLS `transactions_select_own` hanya mengizinkan pembeli membaca
--      transaksinya sendiri. Menambah policy organizer memang mungkin,
--      tetapi query REST tetap bisa diam-diam mengembalikan nol baris bila
--      policy belum ada, sehingga aplikasi sulit membedakan "belum ada
--      penjualan" dari "migrasi belum dijalankan".
--   2. RPC yang tidak ada akan menghasilkan error yang jelas di aplikasi.
--   3. Filter kepemilikan dilakukan eksplisit di server: hanya transaksi
--      pada event dengan `organizer_id = auth.uid()`.
--
-- RPC ini security definer, jadi RLS transaksi dilewati. Jangan pernah
-- menghapus klausa `e.organizer_id = auth.uid()`.
--
-- Rollback:
--   drop function if exists public.organizer_transactions();
--   drop index if exists public.transactions_event_id_idx;

-- Index untuk filter/join transaksi per event.
create index if not exists transactions_event_id_idx
  on public.transactions (event_id);

create or replace function public.organizer_transactions()
returns table (
  transaction_id uuid,
  event_id uuid,
  event_title text,
  ticket_code text,
  ticket_status text,
  buyer_name text,
  buyer_email text,
  buyer_phone text,
  subtotal numeric,
  admin_fee numeric,
  discount numeric,
  total numeric,
  payment_method text,
  transaction_status text,
  created_at timestamptz,
  paid_at timestamptz,
  checked_in_at timestamptz
)
language plpgsql
security definer
set search_path = public, auth
stable
as $$
begin
  if auth.uid() is null then
    raise exception 'Harus login untuk melihat transaksi organizer.';
  end if;

  return query
  select
    t.id,
    t.event_id,
    e.title,
    tk.code,
    tk.status,
    t.buyer_name,
    t.buyer_email,
    t.buyer_phone,
    t.subtotal,
    t.admin_fee,
    t.discount,
    t.total,
    t.payment_method,
    t.status,
    t.created_at,
    t.paid_at,
    tk.checked_in_at
  from public.transactions t
  join public.events e on e.id = t.event_id
  join public.tickets tk on tk.id = t.ticket_id
  where e.organizer_id = auth.uid()
  order by t.created_at desc;
end;
$$;

revoke all on function public.organizer_transactions() from public;
grant execute on function public.organizer_transactions() to authenticated;
