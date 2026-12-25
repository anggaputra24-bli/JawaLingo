/// Tanggal WIB (UTC+7) dari suatu waktu, disimpan sebagai tengah malam UTC.
///
/// Memakai UTC supaya selisih hari selalu tepat dan tidak bergantung zona waktu perangkat.
DateTime wibDate(DateTime time) {
  final wib = time.toUtc().add(const Duration(hours: 7));
  return DateTime.utc(wib.year, wib.month, wib.day);
}
