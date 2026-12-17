/// Aturan bisnis organizer: satu organizer hanya boleh memiliki satu event.
const int maxEventsPerOrganizer = 1;

/// Pesan batas yang dipakai bersama oleh UI, mock, dan pemetaan error server.
const String organizerEventLimitMessage =
    'Setiap organizer hanya dapat memiliki satu event. '
    'Ubah atau hapus event yang sudah ada.';
