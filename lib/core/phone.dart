/// Utilitas nomor HP/WhatsApp: format dan validasi dipakai bersama oleh
/// profil pengguna dan form checkout.
final RegExp _phoneSeparators = RegExp(r'[\s\-().]');
final RegExp _phonePattern = RegExp(r'^\+?[0-9]{9,15}$');

/// Hilangkan spasi dan pemisah umum agar nomor tersimpan konsisten.
String normalizePhone(String? value) =>
    (value ?? '').replaceAll(_phoneSeparators, '').trim();

/// Validasi nomor HP. Kosong ditolak kecuali [allowEmpty] bernilai true.
String? validatePhone(String? value, {bool allowEmpty = false}) {
  final phone = normalizePhone(value);
  if (phone.isEmpty) {
    return allowEmpty ? null : 'Nomor HP wajib diisi.';
  }
  if (!_phonePattern.hasMatch(phone)) return 'Nomor HP tidak valid.';
  return null;
}
