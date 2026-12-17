$ErrorActionPreference = 'Stop'
# Konfigurasi diisi saat menjalankan skrip:
# $supabaseUrl = '<SUPABASE_URL>'
# $anonKey = '<SUPABASE_ANON_KEY>'  # jangan pernah menuliskan key asli di sini

# Step 1: Try to update an existing user's profile to admin
# First, let's check if there are any existing profiles
Write-Host "=== Super Admin Creation Script ===" -ForegroundColor Cyan
Write-Host ""

# The easiest way is to run SQL in Supabase Studio:
# 1. Go to https://supabase.esdmpwwtapdgcusteiny.studio.sql.com/project/esdmpwwtapdgcusteiny
# 2. Run: update public.profiles set role = 'admin' where id = '<USER_ID>';
# 3. Or create a new user first, then update their profile

Write-Host "Cara membuat akun Super Admin:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Buka Supabase Studio: https://supabase.esdmpwwtapdgcusteiny.studio.sql.com/project/esdmpwwtapdgcusteiny"
Write-Host "2. Buka tab SQL Editor"
Write-Host "3. Pilih salah satu opsi berikut:" -ForegroundColor Gray

Write-Host ""
Write-Host "OPSI A: Update profil exist menjadi admin" -ForegroundColor Green
Write-Host "   - Dapatkan user_id dari Authentication > Users di Supabase Dashboard"
Write-Host "   - Jalankan SQL ini:"
Write-Host "   `update public.profiles set role = 'admin' where id = '<USER_ID>';`" -ForegroundColor White
Write-Host "   - Ganti <USER_ID> dengan id pengguna yang akan dijadikan admin"
Write-Host ""

Write-Host "OPSI B: Buat user baru lalu jadikan admin" -ForegroundColor Green
Write-Host "   - Klik 'Sign Up' di Supabase Auth untuk membuat user baru"
Write-Host "   - Catat user_id yang didapat dari halaman Users"
Write-Host "   - Jalankan SQL: `update public.profiles set role = 'admin' where id = '<USER_ID>';`"
Write-Host ""

Write-Host "OPSI C: Gunakan email/password yang sudah ada" -ForegroundColor Green
Write-Host "   - Gunakan email yang sudah terdaftar di Supabase Auth (mis. akun smoke)"
Write-Host "   - Masuk ke Authentication > Users di Supabase Dashboard, dapatkan user_id-nya"
Write-Host "   - Jalankan SQL update role menjadi 'admin'"
Write-Host ""

Write-Host "Setelah role di-set menjadi 'admin', user tersebut akan:" -ForegroundColor Yellow
Write-Host "  - Mengakses semua event di aplikasi EventKuy"
Write-Host "  - Bisa mengatur/mengelola event tanpa batasan organizer_id"
Write-Host "  - Memiliki akses penuh melalui RLS (dibatas oleh policies di database)"
Write-Host ""

Write-Host "Catatan Penting:" -ForegroundColor Red
Write-Host "  - Role 'admin' di profiles hanyalah lapisan awal; otorisasi sebenarnya dikontrol oleh RLS policies di Supabase."
Write-Host "  - Pastikan RLS policies mengizinkan admin melakukan operasi yang dibutuhkan."
Write-Host "  - Jangan commit supabase.local.json atau service role key ke repository."