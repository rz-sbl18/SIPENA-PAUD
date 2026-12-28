/// Platform tanpa dukungan unduh: tidak melakukan apa pun dan mengembalikan
/// false supaya pemanggil bisa menampilkan cara lain (misalnya Salin).
Future<bool> downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'text/csv',
}) async {
  return false;
}
